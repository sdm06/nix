#!/usr/bin/env bash
# rebuild.sh — apply this flake on an already-installed system.
#
#   ./rebuild.sh                 # detect host (macbook / vm / generic / Darwin macbook)
#   ./rebuild.sh macbook         # explicit host name
#   ./rebuild.sh --update        # flake update first, then rebuild
#
# On NixOS:  sudo nixos-rebuild switch --flake <dir>#<host>
# On macOS:  sudo darwin-rebuild switch --flake <dir>#macbook
set -euo pipefail

SELF_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
UPDATE=0
HOST=""

for arg in "$@"; do
	case "$arg" in
		--update) UPDATE=1 ;;
		-h|--help)
			sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'
			exit 0
			;;
		macbook|vm|generic) HOST="$arg" ;;
		*) echo "Unknown argument: $arg" >&2; exit 2 ;;
	esac
done

if [[ $(uname -s) == "Darwin" ]]; then
	HOST="${HOST:-macbook}"
	((UPDATE)) && nix flake update --flake "$SELF_DIR"
	exec sudo darwin-rebuild switch --flake "$SELF_DIR#$HOST"
fi

if [[ -z $HOST ]]; then
	HOST=$(hostname -s 2>/dev/null || hostname)
	case "$HOST" in
		sdm-macbook) HOST="macbook" ;;
		sdm-vm) HOST="vm" ;;
		*) HOST="generic" ;;
	esac
fi

((UPDATE)) && nix flake update --flake "$SELF_DIR"
exec sudo nixos-rebuild switch --flake "$SELF_DIR#$HOST"
