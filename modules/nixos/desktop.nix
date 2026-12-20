{ config, lib, pkgs, ... }:

{
  # X11 only; no display manager. Log in on a tty and run `startx`
  # (uses ~/.xinitrc from modules/home/linux.nix, which starts dwmblocks + dwm).
  services.xserver.enable = true;
  services.xserver.videoDrivers = lib.mkDefault [ "modesetting" ];
  services.xserver.displayManager.startx.enable = true;

  services.libinput.enable = true;

  services.xserver.windowManager.dwm = {
    enable = true;
    package = pkgs.dwm-lukes;
  };

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    dejavu_fonts
  ];
  fonts.fontconfig.enable = true;

  environment.systemPackages = with pkgs; [
    # dwm/st/dmenu/dwmblocks built from source by pkgs/*.nix
    st-lukes
    dmenu-lukes
    dwmblocks-lukes
    dwmblocks-scripts
    bc

    # X11 utilities used by dwm/st/dmenu and Neovim clipboard in X11
    xclip
    xsetroot
    xrandr
    xrdb
    feh
    dbus
  ];
}
