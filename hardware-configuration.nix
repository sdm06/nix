# Placeholder hardware configuration.
# nix/install.sh overwrites this file in the installed copy of the flake with
# the output of `nixos-generate-config --show-hardware-config`.
# The values below match the disk layout created by install.sh so the flake
# also evaluates/builds before installation.
{ lib, ... }:
{
  fileSystems."/" = {
    device = "/dev/disk/by-label/nixos";
    fsType = "ext4";
  };
  fileSystems."/boot" = {
    device = "/dev/disk/by-label/NIXOSBOOT";
    fsType = "vfat";
    options = [ "fmask=0022" "dmask=0022" ];
  };
  swapDevices = [
    { device = "/dev/disk/by-label/nixos-swap"; }
  ];
}
