#!/usr/bin/env bash
# build-iso.sh — build the custom NixOS live ISO (flakes ready, clone/config tools included).
# Run on any machine with Nix + flakes enabled:
#   ./build-iso.sh
# Result: ./result/iso/*.iso (symlink `result`)
set -euo pipefail

SELF_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
export NIX_CONFIG="${NIX_CONFIG:-experimental-features = nix-command flakes}"

if command -v nix >/dev/null 2>&1; then
	nix build "$SELF_DIR#installer-iso" "$@"
	echo "ISO built at: $SELF_DIR/result/iso/"
	ls -lh "$SELF_DIR/result/iso/"
elif command -v podman >/dev/null 2>&1 || command -v docker >/dev/null 2>&1; then
	RUNTIME=podman
	command -v podman >/dev/null 2>&1 || RUNTIME=docker
	echo "nix not found; building inside $RUNTIME container..."
	"$RUNTIME" run --rm -v "$SELF_DIR:/work:Z" -w /work \
		docker.io/nixos/nix \
		sh -c 'NIX_CONFIG="experimental-features = nix-command flakes" nix --extra-experimental-features "nix-command flakes" build .#installer-iso --print-build-logs'
	echo "ISO built at: $SELF_DIR/result/iso/"
	ls -lh "$SELF_DIR/result/iso/"
else
	echo "Need nix, podman or docker to build the ISO." >&2
	exit 1
fi
