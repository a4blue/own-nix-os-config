{
  description = "Main Flake";

  inputs = {
    # Nixpkgs
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable-small";
    #nixpkgs.url = "github:nixos/nixpkgs/41313869bff02ea15daf55894dbfa311bb6af095";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-unstable";
    #bcachefs-1-40-x.url = "github:nixos/nixpkgs/9927fa2a0e7b885e5069efdae731a75fcc48c546";
    fix.url = "github:nixos/nixpkgs/fecad1098bcebbae80e4954b6fc1c8733a30027f";

    copyparty.url = "github:9001/copyparty";

    llm-pkgs = {
      url = "git+https://codeberg.org/anish/llm-pkgs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    impermanence = {
      url = "github:nix-community/impermanence";
    };

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-inspect = {
      url = "github:bluskript/nix-inspect";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim = {
      url = "github:nix-community/nixvim";
    };

    own-nixvim = {
      url = "github:a4blue/own-nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake-utils.url = "github:numtide/flake-utils/main";

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    nc4nix = {
      url = "github:helsinki-systems/nc4nix";
      flake = false;
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    firefox = {
      url = "github:nix-community/flake-firefox-nightly";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    proton-manager = {
      url = "github:a4blue/proton-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs = {
    self,
    nixpkgs,
    nixpkgs-stable,
    flake-utils,
    ...
  } @ inputs:
    flake-utils.lib.eachDefaultSystem (
      system: let
        pkgs = import nixpkgs {inherit system;};
      in {
        formatter = pkgs.alejandra;
        devShells = {
          default = pkgs.mkShell {
            NIX_CONFIG = "experimental-features = nix-command flakes";
            packages = with pkgs; [
              gnupg
              sops
              nix
              git
              nvd
              age
              just
              nix-tree
              nix-output-monitor
              statix
              nh
              nix-du
              inputs.own-nixvim.packages.${system}.default
            ];
            shellHook = ''
              export PS1="\n[\u@nix-shell:\w\]$:\n"
            '';
          };
        };
        packages = import ./default.nix {inherit pkgs;};
      }
    )
    // (let
      inherit (self) outputs;
      system = "x86_64-linux";
      pkgs-stable = import nixpkgs-stable {
        inherit system;
        config.allowUnfree = true;
        config.problems.handlers = {
          # gtk2 is being used by lutris
          "gtk+".broken = "warn";
        };
      };
    in {
      nixosConfigurations = {
        # nix build ./#nixosConfigurations.homelab.config.system.build.toplevel
        homelab = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit
              inputs
              outputs
              system
              pkgs-stable
              ;
          };
          modules = [
            {nixpkgs.hostPlatform = "x86_64-linux";}
            inputs.sops-nix.nixosModules.sops
            inputs.home-manager.nixosModules.home-manager
            inputs.impermanence.nixosModules.impermanence
            inputs.lanzaboote.nixosModules.lanzaboote
            inputs.llm-pkgs.nixosModules.litellm
            inputs.copyparty.nixosModules.default
            ./systems/homelab/configuration.nix
            ./overlays/previous.nix
          ];
        };
        # nix build ./#nixosConfigurations.desktop.config.system.build.toplevel
        desktop = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit
              inputs
              outputs
              system
              pkgs-stable
              ;
          };
          modules = [
            inputs.sops-nix.nixosModules.sops
            inputs.home-manager.nixosModules.home-manager
            inputs.impermanence.nixosModules.impermanence
            inputs.lanzaboote.nixosModules.lanzaboote
            #inputs.llm-pkgs.nixosModules.litellm
            ./systems/desktop/configuration.nix
            ./overlays/previous.nix
          ];
        };
        # nix build ./#nixosConfigurations.laptop-nix.config.system.build.toplevel
        laptop-nix = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit
              inputs
              outputs
              system
              pkgs-stable
              ;
          };
          modules = [
            inputs.sops-nix.nixosModules.sops
            inputs.home-manager.nixosModules.home-manager
            inputs.impermanence.nixosModules.impermanence
            inputs.lanzaboote.nixosModules.lanzaboote
            #inputs.llm-pkgs.nixosModules.litellm
            ./systems/laptop-nix/configuration.nix
            ./overlays/previous.nix
          ];
        };
        # nix build .#nixosConfigurations.iso.config.system.build.isoImage
        iso = nixpkgs.lib.nixosSystem {
          specialArgs = {inherit inputs outputs system;};
          modules = [
            {nixpkgs.hostPlatform = "x86_64-linux";}
            (nixpkgs + "/nixos/modules/installer/cd-dvd/installation-cd-minimal-new-kernel-no-zfs.nix")
            ./systems/iso/configuration.nix
          ];
        };
        # nix build .#nixosConfigurations.gui-iso.config.system.build.isoImage
        gui-iso = nixpkgs.lib.nixosSystem {
          specialArgs = {inherit inputs outputs system;};
          modules = [
            {nixpkgs.hostPlatform = "x86_64-linux";}
            (nixpkgs + "/nixos/modules/installer/cd-dvd/installation-cd-graphical-calamares-plasma6.nix")
            ./systems/iso/configuration.nix
          ];
        };
      };
    });
}
