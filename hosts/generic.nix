{ config, lib, pkgs, ... }:

{
  imports = [
    ../hardware-configuration.nix
    ../modules/nixos/base.nix
    ../modules/nixos/desktop.nix
  ];

  networking.hostName = "sdm-nixos";

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
}
