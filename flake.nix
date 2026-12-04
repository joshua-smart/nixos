{
  description = "joshua-smart nixos config";

  inputs = {
    nixpkgs.url = "nixpkgs/nixos-26.05";

    nixpkgs-unstable.url = "nixpkgs/nixos-unstable";

    nixpkgs-orca-slicer.url = "github:FirelightFlagboy/nixpkgs/1d6b6f1d0c8b03f806b753bebcf1f4e6bc9d1e72";

    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.05";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager/release-26.05";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";

    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nixpkgs-unstable,
      nixpkgs-orca-slicer,
      nix-darwin,
      home-manager,
      sops-nix,
      nix-index-database,
    }:
    let
      lib = nixpkgs.lib;

      pkgs-linux = import nixpkgs {
        system = "x86_64-linux";
        config.allowUnfree = true;
        overlays = [
          (final: prev: {
            unstable = import nixpkgs-unstable {
              system = "x86_64-linux";
              config.allowUnfree = true;
            };
            myPackages = lib.filesystem.packagesFromDirectoryRecursive {
              callPackage = final.callPackage;
              directory = ./pkgs;
            };
            orca-slicer = (import nixpkgs-orca-slicer { system = "x86_64-linux"; }).orca-slicer;
          })
        ];
      };

      pkgs-darwin = import nixpkgs {
        system = "aarch64-darwin";
        config.allowUnfree = true;
        overlays = [
          (final: prev: {
            unstable = import nixpkgs-unstable {
              system = "aarch64-darwin";
              config.allowUnfree = true;
            };
            myPackages = lib.filesystem.packagesFromDirectoryRecursive {
              callPackage = final.callPackage;
              directory = ./pkgs;
            };
          })
        ];
      };

      myNixosSystem =
        host:
        lib.nixosSystem {
          pkgs = pkgs-linux;
          system = "x86_64-linux";
          modules = [
            ./hosts/${host}/configuration.nix
            sops-nix.nixosModules.sops
          ];
          specialArgs = {
            inherit host inputs;
          };
        };

      myHomeManagerConfiguration =
        user: host: pkgs:
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          modules = [
            ./hosts/${host}/home.nix
            sops-nix.homeManagerModules.sops
            nix-index-database.homeModules.default
          ];
          extraSpecialArgs = {
            inherit
              user
              host
              inputs
              ;
          };
        };
    in
    {
      nixosConfigurations = {
        laptop = myNixosSystem "laptop";
        desktop = myNixosSystem "desktop";
      };
      darwinConfigurations."work" = nix-darwin.lib.darwinSystem {
        pkgs = pkgs-darwin;
        modules = [
          ({ ... }: {
            system.configurationRevision = self.rev or self.dirtyRev or null;
          })
          ./hosts/work/darwin.nix
        ];
      };
      homeConfigurations = {
        "js@laptop" = myHomeManagerConfiguration "js" "laptop" pkgs-linux;
        "js@desktop" = myHomeManagerConfiguration "js" "desktop" pkgs-linux;
        "js@work" = myHomeManagerConfiguration "js" "work" pkgs-darwin;
      };

      devShells."x86_64-linux".default = pkgs-linux.mkShell {
        packages = with pkgs-linux; [
          ssh-to-age
          age
          sops
        ];
      };
      devShells."aarch64-darwin".default = pkgs-darwin.mkShell {
        packages = with pkgs-darwin; [
          ssh-to-age
          age
          sops
        ];
      };
    };
}
