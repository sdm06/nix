# sdm Nix config

Flake-based configuration for:
- **NixOS** hosts (x86_64-linux): MacBookPro11,4, QEMU/VirtualBox VMs, generic PCs, and a custom live/install ISO.
- **Home Manager** for user `sdm` on both NixOS and macOS.
- **nix-darwin** on the MacBookPro11,4 running macOS (`x86_64-darwin`, pinned to nixpkgs 26.05).

## Structure

```
flake.nix                  # inputs + all outputs (NixOS, Darwin, packages, devShell)
flake.lock
install.sh                 # run inside the live ISO: partitions disk + nixos-install
rebuild.sh                 # apply the flake on an installed NixOS or macOS system
build-iso.sh               # build the custom live ISO (nix, or podman/docker if no nix)
hardware-configuration.nix # placeholder; overwritten by install.sh on the target copy
wayland-packages.nix       # shared Wayland/river runtime + build package sets
hosts/
  installer.nix            # live ISO: flakes enabled, git/neovim/tools + nvim config
  macbook.nix              # NixOS on MacBookPro11,4 (includes macbook hardware module)
  vm.nix                   # NixOS VM (includes qemu/spice guest module)
  generic.nix              # NixOS for other devices (no MacBook/VM-specific modules)
  darwin-macbook.nix       # nix-darwin + Home Manager for macOS on the MacBook
modules/nixos/
  base.nix                 # Nix settings, locale, NetworkManager, PipeWire, user sdm
  desktop.nix              # X11 + libinput + dwm session (no display manager; startx)
  wayland.nix              # installs Wayland/river dev + runtime packages
  macbook.nix              # Apple/Broadcom hardware ONLY for hosts/macbook.nix
  vm.nix                   # VM guest support ONLY for hosts/vm.nix
  home.nix                 # wires Home Manager into NixOS
modules/home/
  default.nix              # shared HM packages, git, bash, nvim/tmux/sessionizer
  linux.nix                # Linux-only tools + ~/.xinitrc (starts dwmblocks + dwm)
  darwin.nix               # macOS-only tools (only on the MacBook)
pkgs/
  dwm.nix st.nix dmenu.nix dwmblocks.nix  # built from pinned lukesmithxyz sources
  dwmblocks-scripts.nix    # sb-* status scripts used by dwmblocks config.h
  overlay.nix
nvim/                      # self-contained copy of the Neovim config
tmux.conf, tmux-sessionizer
```

## What is installed

- **Shell/CLI:** git, neovim, tmux, ripgrep, fd, fzf, jq, tree, gh, lazygit, btop, htop, etc.
- **Browser:** Firefox (`firefox`) is installed in Home Manager for both NixOS and macOS.
- **Languages / LSP / formatters** (matching the Neovim config): C/C++ (clang, clang-tools, gcc, gdb, make, cmake, ninja), Go (go, gopls, delve), Rust (rustc, cargo, rust-analyzer, rustfmt, clippy), Zig (zig, zls), Lua (lua5_4, lua-language-server, stylua), JS/TS/Web (nodejs, prettier, typescript, vtsls, vscode-langservers-extracted, tailwindcss-language-server), Python helper.
- **Nix LSP:** `nil` and `nixfmt` are installed by Home Manager on NixOS/macOS only. `nvim/lua/sdm/lazy/lsp.lua` enables `nil_ls` only when `nil` is on PATH; `conform.lua` adds `nixfmt` and `treesitter.lua` adds the `nix` parser under the same condition. The Arch setup is unaffected.
- **dwm stack, built from source (not nixpkgs packages):** `dwm`, `st`, `dmenu`, `dwmblocks` from `lukesmithxyz` pinned commits in `pkgs/`, plus `dwmblocks-scripts` (`sb-clock`, `sb-battery`, `sb-volume`, `sb-internet`, `sb-nettraf`, `sb-memory`, `sb-cpu`, and quiet stubs for the remaining configured blocks).
- **X11 / dwm startup:** no display manager. After boot, log in on a tty as `sdm` and run `startx`. `~/.xinitrc` starts `dwmblocks` and `exec dwm` inside `dbus-run-session`. X11 clipboard works via `xclip`.
- **Wayland for building your own WM:** river, wlroots, wayland, wayland-protocols, wlr-protocols, wayland-scanner, libxkbcommon, libinput, libdrm, pixman, cairo, pango, libGL, libgbm, seatd, xwayland, xwayland-satellite, portal packages, foot/grim/slurp/wlr-randr/swaybg/etc. Run `nix develop` in this directory for headers + pkg-config + meson/cmake/ninja/clang/gcc/zig/rust/go.
- **MacBookPro11,4 only** (`modules/nixos/macbook.nix`, imported only by `hosts/macbook.nix`): `broadcom_sta` (`wl`) Wi-Fi with BCM4360 on the 6.12 LTS kernel (avoids the `wl` jump_label BUG on 6.18, NixOS/nixpkgs#423858), `facetimehd` + calibration, `hardware.enableAllFirmware`, `applesmc`, `apple_gmux`, `hid_apple`, backlight params, thermald/TLP, plus `usbmuxd` + `ipheth` for iPhone USB tethering; these packages/drivers are absent from `vm` and `generic`. `hosts/darwin-macbook.nix` + `modules/home/darwin.nix` hold the macOS-only defaults and tools.

## Install from the live ISO

Use the custom ISO built from this flake (`./build-iso.sh`) or an official NixOS ISO; both support flakes. Inside the live environment:

```bash
git clone https://github.com/sdm06/nix.git ~/nix-config
cd ~/nix-config
# Whole-disk install (ERASES the disk):
sudo ./install.sh --host macbook --disk /dev/nvme0n1
# Dual-boot on a MacBook with macOS on /dev/sda1, ESP on /dev/sda2,
# swap on /dev/sda3 and a Linux partition on /dev/sda4:
sudo ./install.sh --host macbook --esp /dev/sda2 --swap /dev/sda3 --root /dev/sda4
# VM example:
# sudo ./install.sh --host vm --disk /dev/vda --yes
```

In whole-disk mode `install.sh` creates a 4K-aligned GPT layout (1 GiB ESP `NIXOSBOOT`, 8 GiB swap `nixos-swap`, ext4 root `nixos`). With `--esp/--swap/--root` it reuses existing partitions: the ESP (must be FAT32) is mounted at `/boot` and never formatted, swap is reused, and the root partition is preserved unless blank or `--format-root` is passed. `/dev/sda1` (macOS) is not touched.

Both modes then mount the target on `/mnt`, copy this `nix/` folder to `/mnt/home/sdm/nix-config`, overwrite `hardware-configuration.nix` with `nixos-generate-config --show-hardware-config`, and run:

```bash
nixos-install --flake /mnt/home/sdm/nix-config#macbook --no-root-password
```

After reboot: log in on a tty as `sdm` with password `sdm` (change it with `passwd`), then run `startx` to enter dwm. Launch `firefox` from dmenu.

If Wi-Fi is unavailable, connect an iPhone over USB, enable **Personal Hotspot → Allow Others to Join**, unlock it and accept **Trust This Computer** (or run `idevicepair pair` as `sdm`), then load/replug the phone. NetworkManager should automatically pick up the iPhone USB Ethernet interface (`ipheth`) and get DHCP; check with `ip -br link` and `nmcli device status`.

On the MacBook, systemd-boot is installed with `canTouchEfiVariables = false` (Apple firmware); hold **Option/Alt** at boot and pick **EFI Boot** if macOS is also present.

The flake is also usable before installing: the custom ISO includes git, neovim (with the same config linked for `/root` and `/home/nixos`), the language toolchains for the live environment, and `nix develop` works after cloning.

## After install / daily use

```bash
cd ~/nix-config
./rebuild.sh                 # auto-detects macbook / vm / generic on NixOS
./rebuild.sh macbook         # explicit
./rebuild.sh --update        # flake update + rebuild
nix develop                  # Wayland/river dev shell (on NixOS)
```

On macOS (nix-darwin), clone the repo, enable flakes and run:

```bash
sudo nix run nix-darwin/nix-darwin-26.05#darwin-rebuild -- switch --flake .#macbook
./rebuild.sh --update        # afterwards: sudo darwin-rebuild switch --flake .#macbook
```

Note: `x86_64-darwin` (Intel macOS) was dropped in nixpkgs 26.11, so the Darwin inputs are pinned to `nixos-26.05`, `home-manager/release-26.05`, and `nix-darwin-26.05`. NixOS hosts stay on `nixos-unstable`, except the MacBook which pins `linuxPackages_6_12` for the Broadcom `wl` driver. `broadcom_sta` is flagged insecure upstream; `modules/nixos/macbook.nix` allows that package only and enables `usbmuxd` for iPhone USB tethering.

If you want another Linux distro on the MacBook instead of NixOS, Fedora Workstation or Arch Linux have the best MacBookPro11,4 support (Broadcom `wl`, `facetimehd`, applesmc); this flake's `macbook` host is recommended for a reproducible setup.
