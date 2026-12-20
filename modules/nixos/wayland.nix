{ pkgs, ... }:

let
  wayland = import ../../wayland-packages.nix pkgs;
in
{
  # Wayland/river stack for running river and building your own wlroots-based
  # Wayland compositor. Run `nix develop` in the flake for a full dev shell
  # with headers and pkg-config paths.
  environment.systemPackages = wayland.runtime ++ wayland.build;
}
