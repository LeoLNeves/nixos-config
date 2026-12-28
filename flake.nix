{
  description = "Leo's NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    
    disko.url = "github:nix-community/disko";
    disko.inputs.nixpkgs.follows = "nixpkgs";
    
    personal_website.url = "github:LeoLNeves/personal_website";
    personal_website.flake = false;
    
    caddyr_theme.url = "github:LeoLNeves/drive-caddy";
    caddyr_theme.flake = false;

    nixvim.url = "github:nix-community/nixvim";

    cheguei-primeiro.url = "git+ssh://git@github.com/LeoLNeves/cheguei-primeiro";
    cheguei-primeiro.flake = false;

    crimebytelab.url = "git+file:///home/leo/SIRS/SIRS-27_A03?dir=crimebytelab";
    crimebytelab.inputs.microvm.inputs.nixpkgs.follows = "nixpkgs";

    nixos-raspberrypi.url = "github:nvmd/nixos-raspberrypi/main";
  };

  outputs = 
  { self, nixpkgs, home-manager, personal_website, caddyr_theme, ... }@inputs:
  let
    username = "leo";
    domain = "leonardoneves.com";
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system; # Use the specified system
      config.allowUnfree = true; # Allow proprietary software
    };
    lib = nixpkgs.lib;
  in
  {
    nixosConfigurations = {
      shire = lib.nixosSystem {
        inherit system;
        modules = [
          ./hosts/shire
        ];
        specialArgs = {
          host = "shire";
          inherit self inputs username domain;
        };
      };

      rivendell = lib.nixosSystem {
	modules = [ ./hosts/rivendell ];
	specialArgs = {
	  host = "rivendell";
	  inherit self inputs username domain;
	};
      };

      isengard = lib.nixosSystem {
        inherit system;
        modules = [
          ./hosts/isengard
          inputs.disko.nixosModules.disko
        ];
        specialArgs = {
          host = "isengard";
          inherit self inputs username domain personal_website;
        };
      };

      virtus = lib.nixosSystem {
        inherit system;
        modules = [
          ./hosts/virtus
	  inputs.crimebytelab.nixosModules.host
        ];
        specialArgs = {
          host = "virtus";
          username = "virtus"; # this machine was installed with a "virtus" user, so keep it
          inherit self inputs domain personal_website caddyr_theme;
        };
      };
    };
  };
}
