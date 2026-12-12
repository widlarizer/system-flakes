{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixos-vscode-server.url = "github:nix-community/nixos-vscode-server";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mesa-xe2enc = {
      url = "gitlab:widlarizer/mesa/anv-xe2-encode-v2?host=gitlab.freedesktop.org";
      flake = false;
    };
  };

  outputs = { nixpkgs, home-manager, disko, ... } @ inputs: {
    nixosConfigurations = {
      fridge = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
        };
        modules = [
          ./hosts/fridge/configuration.nix
          ./modules/common.nix
          ./modules/desktop-environment.nix
          ./modules/dev.nix
          ./modules/gaming.nix
          ./modules/music.nix
          ./modules/media-server.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-bak";
            home-manager.users.emil = import ./home/common.nix;
          }
        ];
      };

      xps = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
        };
        modules = [
          ./hosts/xps/configuration.nix
          ./modules/common.nix
          ./modules/desktop-environment.nix
          ./modules/dev.nix
          ./modules/gaming.nix
          ./modules/music.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-bak";
            home-manager.users.emil = import ./home/common.nix;
          }
        ];
      };

      blahaj = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
        };
        modules = [
          ./hosts/blahaj/configuration.nix
          ./modules/common.nix
          ./modules/desktop-environment.nix
          ./modules/dev.nix
          ./modules/gaming.nix
          ./modules/media-server.nix
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-bak";
            home-manager.users.emil = import ./home/common.nix;
            home-manager.users.adam = { lib, ... }: {
              imports = [ ./home/common.nix ];
              # don't commit as emil or maintain emil's repos
              programs.git.settings.user = lib.mkForce { };
              programs.git.maintenance.enable = lib.mkForce false;
            };
          }
        ];
      };

      ass = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
        };
        modules = [
          ./hosts/ass/configuration.nix
          ./hosts/ass/disk-config.nix
          ./modules/server.nix
          disko.nixosModules.disko
        ];
      };

      nas = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = {
          inherit inputs;
        };
        modules = [
          ./hosts/nas/configuration.nix
          ./modules/server.nix
          disko.nixosModules.disko
        ];
      };
    };
  };
}
