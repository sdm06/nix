{ config, lib, pkgs, ... }:

{
  # MacBookPro11,4 (15-inch, Mid-2015) hardware support.
  # This module is imported ONLY by hosts/macbook.nix, so other machines
  # (VMs, generic desktops) never pull in Broadcom/FaceTime firmware or
  # Apple-specific drivers.
  nixpkgs.config.allowUnfree = true;
  hardware.enableAllFirmware = true;

  # FaceTime HD camera (BCM1570) + calibration files
  hardware.facetimehd.enable = true;
  hardware.facetimehd.withCalibration = true;

  # Broadcom BCM4360 Wi-Fi (needs the proprietary `wl` driver).
  # broadcom-sta is flagged insecure upstream (unmaintained vendor driver);
  # clear only that flag for this package so it builds without pinning a
  # kernel-specific package name.
  nixpkgs.overlays = [
    (final: prev: {
      linuxPackages = prev.linuxPackages // {
        broadcom_sta = prev.linuxPackages.broadcom_sta.overrideAttrs (old: {
          meta = (old.meta or { }) // {
            knownVulnerabilities = [ ];
          };
        });
      };
    })
  ];
  boot.kernelPackages = lib.mkForce pkgs.linuxPackages;
  boot.extraModulePackages = [ pkgs.linuxPackages.broadcom_sta ];
  boot.kernelModules = [
    "wl"
    "applesmc"
    "apple_gmux"
    "hid_apple"
    "i915"
    "amdgpu"
    "snd_hda_intel"
  ];
  boot.blacklistedKernelModules = [
    "b43"
    "ssb"
    "bcma"
    "brcmfmac"
  ];

  # Apple backlight / keyboard / audio quirks
  boot.kernelParams = [ "acpi_backlight=vendor" ];
  boot.extraModprobeConfig = ''
    options hid_apple fnmode=2
    options snd_hda_intel power_save=0
  '';

  # Laptop power/thermal management
  services.thermald.enable = true;
  services.tlp.enable = true;
  services.upower.enable = true;

  # MacBook-specific userspace tools
  environment.systemPackages = with pkgs; [
    acpi
    brightnessctl
    lm_sensors
    usbutils
    pciutils
    smartmontools
    nvme-cli
    broadcom-bt-firmware
  ];
}
