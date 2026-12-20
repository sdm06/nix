{ pkgs, lib, ... }:

{
  # macOS-only packages for the MacBookPro11,4 (nix-darwin host).
  home.packages = with pkgs; [
    coreutils
    gnused
    gnutar
    watch
    terminal-notifier
  ];
}
