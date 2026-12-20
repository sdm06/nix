{ config, lib, pkgs, ... }:

{
  # MacBookPro11,4 (15-inch, Mid-2015) hardware support.
  # This module is imported ONLY by hosts/macbook.nix, so other machines
  # (VMs, generic desktops) never pull in Broadcom/FaceTime firmware or
  # Apple-specific drivers.
  nixpkgs.config.allowUnfree = true;
  # Broadcom STA is flagged insecure upstream (unmaintained vendor driver) but
  # is the only driver for the BCM4360 Wi-Fi card. Allow this package only;
  # this also applies to config.boot.kernelPackages after NixOS extends it.
  nixpkgs.config.allowInsecurePredicate = pkg: (pkg.pname or "") == "broadcom-sta";
  hardware.enableAllFirmware = true;

  # FaceTime HD camera (BCM1570) + calibration files
  hardware.facetimehd.enable = true;
  hardware.facetimehd.withCalibration = true;

  # Broadcom BCM4360 Wi-Fi (needs the proprietary `wl` driver). Use the
  # package from config.boot.kernelPackages so it is built against the exact
  # kernel the system boots.
  #
  # Keep the MacBook on the 6.12 LTS kernel: broadcom-sta's wl module hits a
  # jump_label kernel BUG on 6.18 (NixOS/nixpkgs#423858). 6.12 loads wl
  # cleanly, and facetimehd/other MacBook modules build against it too.
  boot.kernelPackages = lib.mkForce pkgs.linuxPackages_6_12;
  boot.extraModulePackages = [ config.boot.kernelPackages.broadcom_sta ];
  boot.kernelModules = [
    "wl"
    "ipheth" # Apple iPhone USB Ethernet (Personal Hotspot)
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
    "brcmsmac"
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

  # iPhone USB tethering: usbmuxd handles pairing/trust so the iPhone exposes
  # its USB Ethernet gadget (bound by ipheth above) to NetworkManager.
  services.usbmuxd.enable = true;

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
    libimobiledevice
  ];
}
