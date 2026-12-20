{ config, lib, pkgs, inputs, ... }:

{
  imports = [
    inputs.home-manager-darwin.darwinModules.home-manager
  ];

  # macOS host for the same MacBookPro11,4 (x86_64-darwin).
  # nixpkgs-darwin is pinned to 26.05 because 26.11 dropped Intel macOS.
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" ];
    trusted-users = [ "root" "sdm" ];
    auto-optimise-store = true;
  };
  nix.gc = {
    automatic = true;
    interval = { Weekday = 0; Hour = 3; Minute = 0; };
    options = "--delete-older-than 14d";
  };

  system.stateVersion = 6;
  system.primaryUser = "sdm";

  networking.hostName = "sdm-macbook";
  networking.computerName = "sdm-macbook";

  users.users.sdm = {
    name = "sdm";
    home = "/Users/sdm";
    shell = pkgs.bash;
  };

  # MacBook-only macOS defaults
  system.defaults = {
    NSGlobalDomain = {
      AppleInterfaceStyle = "Dark";
      KeyRepeat = 2;
      InitialKeyRepeat = 15;
    };
    trackpad = {
      Clicking = true;
      TrackpadThreeFingerDrag = true;
    };
    dock.autohide = true;
    finder.AppleShowAllExtensions = true;
  };

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.backupFileExtension = "backup";

  home-manager.users.sdm = { ... }: {
    imports = [
      ../modules/home/default.nix
      ../modules/home/darwin.nix
    ];
    home.username = "sdm";
    home.homeDirectory = "/Users/sdm";
    home.stateVersion = "25.11";
  };
}
