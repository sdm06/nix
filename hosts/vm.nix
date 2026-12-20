{ config, lib, pkgs, ... }:

{
  imports = [
    ../hardware-configuration.nix
    ../modules/nixos/base.nix
    ../modules/nixos/desktop.nix
    ../modules/nixos/vm.nix
  ];

  networking.hostName = "sdm-vm";

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
}
