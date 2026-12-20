{ config, lib, pkgs, ... }:

{
  # VM-only additions; imported only by hosts/vm.nix.
  services.qemuGuest.enable = true;
  services.spice-vdagentd.enable = true;
  services.xserver.videoDrivers = lib.mkForce [ "modesetting" ];

  boot.initrd.availableKernelModules = [
    "virtio_pci"
    "virtio_scsi"
    "virtio_blk"
    "virtio_net"
    "9p"
    "9pnet_virtio"
    "sr_mod"
  ];
}
