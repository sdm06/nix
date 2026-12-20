{ config, lib, pkgs, modulesPath, ... }:

{
  imports = [
    "${modulesPath}/installer/cd-dvd/installation-cd-minimal.nix"
  ];

  system.stateVersion = "25.11";

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" "nixos" ];
    auto-optimise-store = true;
  };

  environment.systemPackages = with pkgs; [
    # Clone + use the flake inside the live ISO right away
    git
    neovim
    tmux
    ripgrep
    fd
    fzf
    jq
    tree
    unzip
    zip
    curl
    wget
    openssh
    rsync
    pv
    htop
    nodejs
    # Keep GCC available by name while Clang provides the shared `cc` command.
    (lib.lowPrio gcc)
    gnumake
    clang
    clang-tools
    pkg-config

    # Partitioning / filesystems for install.sh
    parted
    gptfdisk
    dosfstools
    e2fsprogs
    btrfs-progs
    util-linux
  ];

  # Make the Neovim config usable on the live ISO before installation.
  environment.etc."skel/.config/nvim".source = ../nvim;
  system.activationScripts.live-nvim = lib.mkAfter ''
    for h in /root /home/nixos; do
      mkdir -p "$h/.config"
      ln -sfn ${../nvim} "$h/.config/nvim"
    done
  '';
}
