{
  description = "NixOS and nix-darwin configuration flake";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nix-darwin.url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs-darwin";
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    sops-nix.url = "github:Mic92/sops-nix";
    sops-nix.inputs.nixpkgs.follows = "nixpkgs";

    dotfiles.url = "github:Zareix/dotfiles";
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    nixpkgs-unstable,
    nix-darwin,
    ...
  }: let
    globals = import ./vars.nix;

    hosts = [
      {
        name = "default";
      }
      {
        name = "luna";
      }
      {
        name = "jupiter";
      }
    ];

    darwinHosts = [
      {
        name = "mbp-raphael";
        system = "aarch64-darwin";
      }
    ];
  in {
    nixosConfigurations = builtins.listToAttrs (map (host: {
        name = host.name;
        value = nixpkgs.lib.nixosSystem rec {
          system = "x86_64-linux";
          specialArgs = {
            inherit inputs globals;
            pkgs-unstable = import nixpkgs-unstable {
              inherit system;
              config.allowUnfree = true;
            };
            meta = {
              hostname = host.name;
            };
          };
          modules = [
            inputs.sops-nix.nixosModules.sops
            ./modules/common.nix
            inputs.home-manager.nixosModules.home-manager
            ./modules/home-manager.nix
            {
              home-manager.extraSpecialArgs = specialArgs;
            }
            ./hosts/${host.name}
          ];
        };
      })
      hosts);

    darwinConfigurations = builtins.listToAttrs (map (host: {
        name = host.name;
        value = nix-darwin.lib.darwinSystem rec {
          specialArgs = {
            inherit inputs globals;
            pkgs-unstable = import nixpkgs-unstable {
              inherit (host) system;
              config.allowUnfree = true;
            };
            meta = {
              hostname = host.name;
            };
          };
          modules = [
            {
              nixpkgs.hostPlatform = host.system;
            }
            inputs.sops-nix.darwinModules.sops
            ./modules/darwin
            inputs.home-manager.darwinModules.home-manager
            ./modules/home-manager.nix
            {
              home-manager.extraSpecialArgs = specialArgs;
            }
            ./hosts/${host.name}
          ];
        };
      })
      darwinHosts);
  };
}
