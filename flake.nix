{
  description = "sdm NixOS + Home Manager + nix-darwin configuration (dwm, Wayland/river dev, Neovim)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Intel macOS (x86_64-darwin) was dropped in nixpkgs 26.11, so the
    # MacBookPro11,4 on macOS stays on the last supported release.
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixos-26.05";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager-darwin = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
  };

  outputs = { self, nixpkgs, nixpkgs-darwin, home-manager, home-manager-darwin, nix-darwin, ... }@inputs:
  let
    system = "x86_64-linux";

    pkgs = import nixpkgs {
      inherit system;
      overlays = [ self.overlays.default ];
    };

    mkNixos = host:
      nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit inputs self; };
        modules = [ ./hosts/${host}.nix ];
      };

    wayland = import ./wayland-packages.nix pkgs;
  in
  {
    nixosConfigurations = {
      installer = mkNixos "installer";
      macbook = mkNixos "macbook";
      vm = mkNixos "vm";
      generic = mkNixos "generic";
    };

    darwinConfigurations.macbook =
      nix-darwin.lib.darwinSystem {
        system = "x86_64-darwin";
        specialArgs = { inherit inputs self; };
        modules = [ ./hosts/darwin-macbook.nix ];
      };

    overlays.default = import ./pkgs/overlay.nix;

    packages.${system} = {
      dwm = pkgs.dwm-lukes;
      st = pkgs.st-lukes;
      dmenu = pkgs.dmenu-lukes;
      dwmblocks = pkgs.dwmblocks-lukes;
      dwmblocks-scripts = pkgs.dwmblocks-scripts;
      installer-iso = self.nixosConfigurations.installer.config.system.build.isoImage;
      default = pkgs.dwm-lukes;
    };

    # `nix develop` in this directory gives headers, pkg-config files and
    # toolchains for writing a Wayland/wlroots/river-protocol compositor.
    devShells.${system}.default = pkgs.mkShell {
      name = "wayland-river-dev";
      packages = wayland.build;
      buildInputs = wayland.build;
      shellHook = ''
        echo "Wayland/river dev shell: use pkg-config for wayland-client, wayland-protocols, wlroots, xkbcommon, pixman, cairo, pango, libinput, libdrm"
      '';
    };
  };
}
