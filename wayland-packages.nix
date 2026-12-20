# Shared Wayland/river development package set.
# Used both by modules/nixos/wayland.nix (runtime + system dev tools) and by
# the flake devShell (headers, pkg-config, meson, etc.).
pkgs:
{
  runtime = with pkgs; [
    # Compositor and Wayland runtime/protocols
    river
    wayland
    wayland-utils
    wayland-scanner
    wayland-protocols
    wlr-protocols
    wlroots
    libxkbcommon
    libinput
    libdrm
    seatd
    xwayland
    xwayland-satellite

    # Common wlroots/river clients and desktop tools
    foot
    grim
    slurp
    wlr-randr
    swaybg
    swayidle
    swaylock
    mako
    xdg-desktop-portal
    xdg-desktop-portal-wlr
    xdg-desktop-portal-gtk
  ];

  build = with pkgs; [
    # Wayland + river/wlroots stack (headers, libraries, protocols)
    wayland
    wayland-protocols
    wayland-scanner
    wayland-utils
    wlr-protocols
    wlroots
    libxkbcommon
    libinput
    libdrm
    pixman
    cairo
    pango
    libGL
    libgbm
    seatd
    xwayland
    xwayland-satellite
    xdg-desktop-portal-wlr

    # Toolchain for C / Zig / Rust / Go Wayland clients & compositors
    pkg-config
    cmake
    meson
    ninja
    gnumake
    clang
    gcc
    gdb
    zig
    rustc
    cargo
    go
    vulkan-loader
    vulkan-headers
    glslang
    shaderc
  ];
}
