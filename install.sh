#!/usr/bin/env bash
# install.sh — install NixOS from the live ISO using this flake.
#
# Run as root inside the NixOS installation ISO:
#   git clone <repo> ~/nix-config
#   cd ~/nix-config/nix
#   sudo ./install.sh --host macbook --disk /dev/nvme0n1
# or:
#   sudo ./install.sh --host vm --disk /dev/vda --yes
#
# What it does:
#   1. Partitions the disk (GPT: 1G ESP + 8G swap + ext4 root, 4K aligned).
#   2. Formats and mounts the target at /mnt.
#   3. Copies this flake to /mnt/home/sdm/nix-config (without .git).
#   4. Generates and writes hardware-configuration.nix into that copy.
#   5. Runs `nixos-install --flake /mnt/home/sdm/nix-config#<host>`.
#   6. Fixes ownership and unmounts; reboot into LightDM -> dwm.
set -euo pipefail

SELF_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
HOST="macbook"
DISK=""
ASSUME_YES=0
NO_PARTITION=0
ROOT_MNT="/mnt"
USER_NAME="sdm"
USER_UID=1000
USER_GID=100

usage() {
	cat <<EOF
Usage: sudo ./install.sh [--host macbook|vm|generic] --disk /dev/sdX [--yes]
       sudo ./install.sh --host macbook --no-partition --yes

Options:
  --host NAME        NixOS host to install (default: macbook)
  --disk DEVICE      Target disk to partition and format (DESTRUCTIVE)
  --no-partition     Skip partitioning/formatting; use already-mounted /mnt
  --yes              Do not ask for confirmation
  -h, --help         Show this help

Notes:
  - Only the ESP (1G), swap (8G) and root (rest) partitions are created;
    UEFI boot is assumed (systemd-boot).
  - The installed config lives at /mnt/home/sdm/nix-config after install.
  - Default user password is "sdm" (set in modules/nixos/base.nix);
    change it after first login with \`passwd\`.
EOF
}

while (($#)); do
	case "$1" in
		--host) HOST="${2:?missing value for --host}"; shift 2 ;;
		--disk) DISK="${2:?missing value for --disk}"; shift 2 ;;
		--no-partition) NO_PARTITION=1; shift ;;
		--yes|-y) ASSUME_YES=1; shift ;;
		-h|--help) usage; exit 0 ;;
		*) echo "Unknown argument: $1" >&2; usage >&2; exit 2 ;;
	esac
done

if [[ $EUID -ne 0 ]]; then
	echo "install.sh must be run as root (sudo)." >&2
	exit 1
fi

export NIX_CONFIG="${NIX_CONFIG:-experimental-features = nix-command flakes}"

for bin in nixos-generate-config nixos-install parted mkfs.vfat mkfs.ext4 mkswap mount umount rsync; do
	command -v "$bin" >/dev/null || { echo "Missing required command: $bin" >&2; exit 1; }
done

case "$HOST" in
	macbook|vm|generic) ;;
	*) echo "Unknown --host '$HOST' (expected macbook, vm or generic)" >&2; exit 2 ;;
esac

if ((NO_PARTITION == 0)); then
	if [[ -z $DISK ]]; then
		echo "Missing --disk DEVICE (or pass --no-partition for pre-mounted /mnt)." >&2
		usage >&2
		exit 2
	fi
	[[ -b $DISK ]] || { echo "Not a block device: $DISK" >&2; exit 1; }

	if ((ASSUME_YES == 0)); then
		echo "WARNING: $DISK will be COMPLETELY ERASED and partitioned for NixOS ($HOST)."
		read -r -p "Type 'yes' to continue: " answer
		[[ $answer == "yes" ]] || { echo "Aborted."; exit 1; }
	fi

	if [[ $DISK =~ [0-9]$ ]]; then
		P="${DISK}p"
	else
		P="${DISK}"
	fi
	ESP="${P}1"
	SWAP="${P}2"
	ROOT="${P}3"

	# Unmount anything from the target disk first.
	umount -R "$ROOT_MNT" 2>/dev/null || true
	swapoff -a 2>/dev/null || true
	for part in "$ESP" "$SWAP" "$ROOT"; do
		[[ -b $part ]] && umount "$part" 2>/dev/null || true
	done

	# 4K-aligned GPT (important for Apple PCIe SSDs and modern NVMe).
	parted -s -a optimal "$DISK" mklabel gpt \
		mkpart ESP fat32 1MiB 1025MiB set 1 esp on \
		mkpart swap linux-swap 1025MiB 9217MiB \
		mkpart root ext4 9217MiB 100%
	partprobe "$DISK" || true
	udevadm settle || true

	wipefs -a "$ESP" >/dev/null 2>&1 || true
	wipefs -a "$SWAP" >/dev/null 2>&1 || true
	wipefs -a "$ROOT" >/dev/null 2>&1 || true

	mkfs.vfat -F 32 -n NIXOSBOOT "$ESP"
	mkswap -L nixos-swap "$SWAP"
	mkfs.ext4 -F -L nixos "$ROOT"

	mkdir -p "$ROOT_MNT"
	mount "$ROOT" "$ROOT_MNT"
	mkdir -p "$ROOT_MNT/boot"
	mount "$ESP" "$ROOT_MNT/boot"
	swapon "$SWAP"
fi

DEST="$ROOT_MNT/home/$USER_NAME/nix-config"

if ((NO_PARTITION == 0)); then
	mkdir -p "$DEST"
	# Copy this self-contained nix/ directory (nvim config included).
	rsync -a --delete --exclude '.git' "$SELF_DIR/" "$DEST/"
else
	if [[ ! -d $DEST ]]; then
		echo "Expected flake at $DEST when using --no-partition." >&2
		exit 1
	fi
fi

# Generate hardware-configuration.nix from the mounted target and place it in
# the installed flake (overwriting the placeholder).
nixos-generate-config --root "$ROOT_MNT" --show-hardware-config >"$DEST/hardware-configuration.nix"

# Make the config owned by the user in the installed system.
mkdir -p "$ROOT_MNT/home/$USER_NAME"
chown "$USER_UID:$USER_GID" "$ROOT_MNT/home/$USER_NAME" "$DEST"
chown -R "$USER_UID:$USER_GID" "$DEST"

echo
echo "Installing $HOST from $DEST ..."
nixos-install --flake "$DEST#$HOST" --no-root-password

chown -R "$USER_UID:$USER_GID" "$ROOT_MNT/home/$USER_NAME" 2>/dev/null || true

echo
echo "NixOS $HOST installed."
echo "The configuration is at /home/$USER_NAME/nix-config on the new system."
echo "Login user: $USER_NAME  password: sdm (change it with 'passwd')."
if ((NO_PARTITION == 0)); then
	umount -R "$ROOT_MNT" 2>/dev/null || true
	swapoff -a 2>/dev/null || true
fi
echo "Reboot now. Log in on a tty as sdm (password: sdm) and run: startx"
