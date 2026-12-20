#!/usr/bin/env bash
# install.sh — install NixOS from the live ISO using this flake.
#
# Run as root inside the NixOS installation ISO:
#   git clone <repo> ~/nix-config
#   cd ~/nix-config/nix
#   # Whole-disk install (ERASES the disk):
#   sudo ./install.sh --host macbook --disk /dev/nvme0n1
#   # Dual-boot / existing partitions (e.g. macOS on /dev/sda1):
#   sudo ./install.sh --host macbook \
#     --esp /dev/sda2 --swap /dev/sda3 --root /dev/sda4
# or:
#   sudo ./install.sh --host vm --disk /dev/vda --yes
#
# What it does:
#   1. Partitions (whole-disk mode) or reuses existing ESP/swap/root partitions.
#   2. Formats what is needed and mounts the target at /mnt.
#   3. Copies this flake to /mnt/home/sdm/nix-config (without .git).
#   4. Generates and writes hardware-configuration.nix into that copy.
#   5. Runs `nixos-install --flake /mnt/home/sdm/nix-config#<host>`.
#   6. Fixes ownership and unmounts; reboot, log in on a tty, run `startx`.
set -euo pipefail

SELF_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
HOST="macbook"
DISK=""
ESP=""
SWAP=""
ROOT=""
EXISTING=0
FORMAT_ROOT=0
ASSUME_YES=0
NO_PARTITION=0
ROOT_MNT="/mnt"
USER_NAME="sdm"
USER_UID=1000
USER_GID=100

usage() {
	cat <<EOF
Usage: sudo ./install.sh [--host macbook|vm|generic] --disk /dev/sdX [--yes]
       sudo ./install.sh [--host macbook|vm|generic] --esp PART --root PART [--swap PART] [--format-root] [--yes]
       sudo ./install.sh --host macbook --no-partition --yes

Options:
  --host NAME        NixOS host to install (default: macbook)
  --disk DEVICE      Target disk to partition and format (DESTRUCTIVE)
  --esp PART         Existing EFI System Partition (FAT32) to reuse, e.g. /dev/sda2
                     (mounted at /boot; never formatted, so macOS stays intact)
  --swap PART        Existing swap partition to reuse, e.g. /dev/sda3
  --root PART        Existing root partition/device, e.g. /dev/sda4
  --format-root      Format --root as ext4 (DESTRUCTIVE); otherwise an existing
                     filesystem is preserved and a blank partition is formatted
  --no-partition     Skip partitioning/mounting; use already-mounted /mnt
  --yes              Do not ask for confirmation
  -h, --help         Show this help

Notes:
  - Whole-disk mode creates ESP (1G), swap (8G) and root (rest).
  - Passing --root/--esp selects existing-partition (dual-boot) mode; nothing
    on the ESP or macOS partitions is modified.
  - For a MacBook with macOS on /dev/sda1, boot/ESP on /dev/sda2, swap on
    /dev/sda3 and a Linux partition on /dev/sda4:
      sudo ./install.sh --host macbook --esp /dev/sda2 --swap /dev/sda3 --root /dev/sda4
  - The installed config lives at /mnt/home/sdm/nix-config after install.
  - Default user password is "sdm" (set in modules/nixos/base.nix);
    change it after first login with \`passwd\`.
EOF
}

while (($#)); do
	case "$1" in
		--host) HOST="${2:?missing value for --host}"; shift 2 ;;
		--disk) DISK="${2:?missing value for --disk}"; shift 2 ;;
		--esp) ESP="${2:?missing value for --esp}"; EXISTING=1; shift 2 ;;
		--swap) SWAP="${2:?missing value for --swap}"; shift 2 ;;
		--root) ROOT="${2:?missing value for --root}"; EXISTING=1; shift 2 ;;
		--existing) EXISTING=1; shift ;;
		--format-root) FORMAT_ROOT=1; shift ;;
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

for bin in nixos-generate-config nixos-install mount umount rsync blkid; do
	command -v "$bin" >/dev/null || { echo "Missing required command: $bin" >&2; exit 1; }
done

case "$HOST" in
	macbook|vm|generic) ;;
	*) echo "Unknown --host '$HOST' (expected macbook, vm or generic)" >&2; exit 2 ;;
esac

if ((EXISTING == 1)); then
	if [[ -z $ROOT || -z $ESP ]]; then
		echo "Existing-partition mode requires both --root PART and --esp PART." >&2
		usage >&2
		exit 2
	fi
	if [[ -n $DISK ]]; then
		echo "Use either --disk DEVICE (whole disk) or --esp/--swap/--root, not both." >&2
		exit 2
	fi
	if ((NO_PARTITION == 1)); then
		echo "Use either --esp/--root or --no-partition, not both." >&2
		exit 2
	fi
elif ((FORMAT_ROOT == 1)); then
	echo "--format-root requires --root PART." >&2
	exit 2
fi

fs_type() {
	blkid -o value -s TYPE "$1" 2>/dev/null | head -n1 || true
}

if ((EXISTING == 1)); then
	for part in "$ESP" "$SWAP" "$ROOT"; do
		[[ -z $part || -b $part ]] || { echo "Not a block device: $part" >&2; exit 1; }
	done

	esp_fs=$(fs_type "$ESP")
	if [[ $esp_fs != "vfat" ]]; then
		echo "Refusing to use $ESP as ESP: filesystem is '${esp_fs:-none}', expected FAT32 (vfat)." >&2
		echo "This partition is left untouched to protect macOS." >&2
		exit 1
	fi

	root_fs=$(fs_type "$ROOT")
	case "$root_fs" in
		apfs|hfsplus|hfs|ntfs|exfat)
			echo "Refusing to install to $ROOT: it contains a $root_fs filesystem (macOS/Windows)." >&2
			exit 1
			;;
	esac

	if ((FORMAT_ROOT == 1)); then
		if ((ASSUME_YES == 0)); then
			echo "WARNING: $ROOT will be COMPLETELY ERASED and formatted as ext4 for NixOS ($HOST)."
			read -r -p "Type 'yes' to continue: " answer
			[[ $answer == "yes" ]] || { echo "Aborted."; exit 1; }
		fi
		format_root=1
	elif [[ -z $root_fs ]]; then
		if ((ASSUME_YES == 0)); then
			echo "WARNING: $ROOT has no filesystem and will be formatted as ext4 for NixOS ($HOST)."
			read -r -p "Type 'yes' to continue: " answer
			[[ $answer == "yes" ]] || { echo "Aborted."; exit 1; }
		fi
		format_root=1
	else
		format_root=0
	fi

	if [[ -n $SWAP ]]; then
		swap_fs=$(fs_type "$SWAP")
		if [[ -z $swap_fs ]]; then
			if ((ASSUME_YES == 0)); then
				echo "WARNING: $SWAP has no filesystem and will be initialized as swap for NixOS ($HOST)."
				read -r -p "Type 'yes' to continue: " answer
				[[ $answer == "yes" ]] || { echo "Aborted."; exit 1; }
			fi
			mkswap -L nixos-swap "$SWAP"
		fi
	fi

	umount -R "$ROOT_MNT" 2>/dev/null || true
	[[ -n $SWAP ]] && swapoff "$SWAP" 2>/dev/null || true
	for part in "$ESP" "$SWAP" "$ROOT"; do
		[[ -n $part && -b $part ]] && umount "$part" 2>/dev/null || true
	done

	if ((format_root == 1)); then
		mkfs.ext4 -F -L nixos "$ROOT"
	fi

	mkdir -p "$ROOT_MNT"
	mount "$ROOT" "$ROOT_MNT"
	mkdir -p "$ROOT_MNT/boot"
	mount "$ESP" "$ROOT_MNT/boot"
	[[ -n $SWAP ]] && swapon "$SWAP"
elif ((NO_PARTITION == 0)); then
	[[ -n $DISK ]] || {
		echo "Missing --disk DEVICE (or pass --esp/--root for existing partitions, or --no-partition for pre-mounted /mnt)." >&2
		usage >&2
		exit 2
	}
	[[ -b $DISK ]] || { echo "Not a block device: $DISK" >&2; exit 1; }

	if ((ASSUME_YES == 0)); then
		echo "WARNING: $DISK will be COMPLETELY ERASED and partitioned for NixOS ($HOST)."
		read -r -p "Type 'yes' to continue: " answer
		[[ $answer == "yes" ]] || { echo "Aborted."; exit 1; }
	fi

	for bin in parted mkfs.vfat mkswap swapon; do
		command -v "$bin" >/dev/null || { echo "Missing required command: $bin" >&2; exit 1; }
	done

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
	[[ -n ${SWAP:-} ]] && swapoff "$SWAP" 2>/dev/null || true
fi
echo "Reboot now. Log in on a tty as sdm (password: sdm) and run: startx"
