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

    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs";

    deploy-rs.url = "github:serokell/deploy-rs";
    deploy-rs.inputs.nixpkgs.follows = "nixpkgs";

    dotfiles.url = "github:Zareix/dotfiles";

    ponytail = {
      url = "github:DietrichGebert/ponytail";
      flake = false;
    };
  };

  outputs = inputs @ {
    self,
    nixpkgs,
    nixpkgs-darwin,
    nixpkgs-unstable,
    nix-darwin,
    deploy-rs,
    ...
  }: let
    globals = import ./vars.nix;

    # Use nixpkgs' cached deploy-rs binary while keeping deploy-rs' flake lib
    deployPkgs = import nixpkgs {
      system = "x86_64-linux";
      overlays = [
        deploy-rs.overlays.default
        (_: prev: {
          deploy-rs = {
            inherit (nixpkgs.legacyPackages.x86_64-linux) deploy-rs;
            inherit (prev.deploy-rs) lib;
          };
        })
      ];
    };

    mkStatixCheck = pkgs:
      pkgs.runCommand "statix-check" {
        nativeBuildInputs = [pkgs.statix];
      } ''
        statix check -c ${self} ${self}
        touch $out
      '';

    mkDeadnixCheck = pkgs:
      pkgs.runCommand "deadnix-check" {
        nativeBuildInputs = [pkgs.deadnix];
      } ''
        deadnix --fail ${self}
        touch $out
      '';

    mkAlejandraCheck = pkgs:
      pkgs.runCommand "alejandra-check" {
        nativeBuildInputs = [pkgs.alejandra];
      } ''
        alejandra --check ${self}
        touch $out
      '';

    hosts = [
      {
        name = "default";
      }
      {
        name = "luna";
        deploy = true;
      }
      {
        name = "jupiter";
        deploy = true;
      }
    ];

    deployHosts = builtins.filter (host: host.deploy or false) hosts;

    darwinHosts = [
      {
        name = "mbp-raphael";
        system = "aarch64-darwin";
      }
    ];
  in {
    nixosConfigurations = builtins.listToAttrs (map (host: {
        inherit (host) name;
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
            inputs.nix-index-database.nixosModules.default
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
        inherit (host) name;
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
            inputs.nix-index-database.darwinModules.default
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

    deploy = {
      sshUser = globals.username;
      user = "root";
      remoteBuild = true;

      nodes = builtins.listToAttrs (map (host: {
          inherit (host) name;
          value = {
            hostname = host.name;
            profiles.system.path = deployPkgs.deploy-rs.lib.activate.nixos self.nixosConfigurations.${host.name};
          };
        })
        deployHosts);
    };

    checks = {
      x86_64-linux =
        (deployPkgs.deploy-rs.lib.deployChecks self.deploy)
        // {
          alejandra = mkAlejandraCheck nixpkgs.legacyPackages.x86_64-linux;
          statix = mkStatixCheck nixpkgs.legacyPackages.x86_64-linux;
          deadnix = mkDeadnixCheck nixpkgs.legacyPackages.x86_64-linux;
        };
      aarch64-darwin = {
        alejandra = mkAlejandraCheck nixpkgs-darwin.legacyPackages.aarch64-darwin;
        statix = mkStatixCheck nixpkgs-darwin.legacyPackages.aarch64-darwin;
        deadnix = mkDeadnixCheck nixpkgs-darwin.legacyPackages.aarch64-darwin;
      };
    };
  };
}
