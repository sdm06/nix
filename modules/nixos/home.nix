{ inputs, lib, pkgs, ... }:

{
  imports = [ inputs.home-manager.nixosModules.home-manager ];

  home-manager.useGlobalPkgs = true;
  home-manager.useUserPackages = true;
  home-manager.backupFileExtension = "backup";

  home-manager.users.sdm = { ... }: {
    imports = [
      ../home/default.nix
      ../home/linux.nix
    ];
    home.username = "sdm";
    home.homeDirectory = "/home/sdm";
    home.stateVersion = "25.11";
  };
}
