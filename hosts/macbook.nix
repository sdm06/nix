{ config, lib, pkgs, ... }:

{
  imports = [
    ../hardware-configuration.nix
    ../modules/nixos/base.nix
    ../modules/nixos/desktop.nix
    ../modules/nixos/macbook.nix
  ];

  networking.hostName = "sdm-macbook";

  # MacBookPro11,4 runs NixOS as UEFI. Apple firmware cannot always write
  # efivar entries; the fallback loader in EFI/BOOT works via the Option
  # (Alt) boot picker.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = false;
}
