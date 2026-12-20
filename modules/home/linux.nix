{ pkgs, lib, ... }:

{
  # Linux-only user tools (X11 + Wayland/river).
  home.packages = with pkgs; [
    # Clipboard providers for Neovim under dwm (X11) and Wayland
    xclip
    wl-clipboard

    # dmenu/xsession helpers
    xsetroot
    xrandr
    xrdb

    # Wayland/river desktop tools
    foot
    grim
    slurp
    wlr-randr
    swaybg
    swayidle
    swaylock
    mako
  ];

  # Start X11/dwm from a tty with `startx` (no display manager).
  home.file.".xinitrc" = {
    executable = true;
    text = ''
      #!/bin/sh
      xsetroot -cursor_name left_ptr 2>/dev/null || true
      if command -v dbus-run-session >/dev/null 2>&1; then
        exec dbus-run-session -- sh -c 'dwmblocks & exec dwm'
      fi
      dwmblocks &
      exec dwm
    '';
  };
}
