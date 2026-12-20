{ config, lib, pkgs, inputs, ... }:

{
  imports = [
    ./home.nix
    ./wayland.nix
  ];

  nixpkgs.overlays = [ (import ../../pkgs/overlay.nix) ];

  system.stateVersion = "25.11";

  # Flakes + sensible Nix defaults
  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" "@wheel" ];
    auto-optimise-store = true;
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Locale / timezone (matches the current workstation)
  time.timeZone = "Europe/Warsaw";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";
  services.xserver.xkb.layout = "us";

  # Networking
  networking.networkmanager.enable = true;
  networking.firewall.enable = true;

  # Audio
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # Bluetooth (harmless on machines without an adapter)
  hardware.bluetooth.enable = true;
  hardware.bluetooth.powerOnBoot = true;

  # Graphics + SSD maintenance
  hardware.graphics.enable = true;
  services.fstrim.enable = true;
  zramSwap.enable = true;

  # Main user
  users.users.sdm = {
    isNormalUser = true;
    description = "Sviatoslav Diachuk";
    home = "/home/sdm";
    uid = 1000;
    extraGroups = [ "wheel" "networkmanager" "video" "audio" "input" "render" ];
    initialPassword = "sdm"; # change with `passwd` after first login
    shell = pkgs.bash;
  };
  security.sudo.wheelNeedsPassword = true;

  programs.dconf.enable = true;

  environment.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
    NIXOS_OZONE_WL = "1";
  };

  environment.systemPackages = with pkgs; [
    git
    neovim
    tmux
    curl
    wget
  ];

  boot.initrd.availableKernelModules = [ "nvme" "ahci" "xhci_pci" "usb_storage" "sd_mod" "sdhci_pci" ];
  boot.loader.systemd-boot.configurationLimit = 10;
}
