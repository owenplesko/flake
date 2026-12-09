{
  description = "My systems flake !";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      nix-darwin,
      llm-agents,
      nur,
      ...
    }@inputs:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs supportedSystems;

      overlayModule = {
        nixpkgs.overlays = [
          llm-agents.overlays.shared-nixpkgs
          nur.overlays.default

          # https://github.com/GroovyLanguageServer/groovy-language-server/pull/102
          (final: prev: {
            groovy-language-server = prev.groovy-language-server.overrideAttrs (old: {
              patches = (old.patches or [ ]) ++ [
                (final.fetchurl {
                  url = "https://github.com/GroovyLanguageServer/groovy-language-server/commit/21f6d1f8d3d9b9ae27674dee0bb1aef7f983977a.patch";
                  hash = "sha256-ZwfOy5ojLOm8PHO827PAoqgOyY8O2zQxp58z1ceUktY=";
                })
              ];
            });
          })
        ];
        nix.settings = {
          extra-substituters = [ "https://cache.numtide.com" ];
          extra-trusted-public-keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
        };
      };
    in
    {
      nixosConfigurations = {
        personal = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          system = "x86_64-linux";
          modules = [
            overlayModule
            ./hosts/personal/configuration.nix
          ];
        };
        server = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };
          system = "x86_64-linux";
          modules = [
            ./hosts/server/configuration.nix
          ];
        };
      };

      darwinConfigurations."Owens-MacBook" = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit inputs; };
        system = "aarch64-darwin";
        modules = [
          overlayModule
          ./hosts/personal-laptop/configuration.nix
        ];
      };

      homeConfigurations."work-laptop" = inputs.home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs {
          system = "aarch64-darwin";
          config.allowUnfree = true;
        };
        extraSpecialArgs = { inherit inputs; };
        modules = [
          overlayModule
          ./hosts/work-laptop/home.nix
        ];
      };

      packages = forAllSystems (system: {
        myNvim = nixpkgs.legacyPackages.${system}.callPackage ./packages/nvim { };
      });

      homeModules.myNvim = ./modules/home-manager/my-nvim;
    };
}
