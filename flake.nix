{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-darwin.url = "github:NixOS/nixpkgs/nixpkgs-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    multiverse.url = "github:fzakaria/nixpkgs-multiverse";

    nix-darwin = {
      url = "github:LnL7/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    determinate = {
      url = "https://flakehub.com/f/DeterminateSystems/determinate/3";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-compat.follows = "flake-compat";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    i915-sriov = {
      url = "github:strongtz/i915-sriov-dkms/2026.11.26";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-minecraft = {
      url = "github:Infinidoge/nix-minecraft";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-compat.follows = "flake-compat";
      inputs.systems.follows = "systems";
    };

    wezterm = {
      url = "github:wezterm/wezterm?dir=nix";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    meridian = {
      url = "github:rynfar/meridian";
      inputs.flake-parts.follows = "flake-parts";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
      inputs.systems.follows = "systems";
    };

    codex-lb = {
      url = "github:Soju06/codex-lb";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };

    # utilities
    flake-parts.url = "github:hercules-ci/flake-parts";

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # non-flakes
    btop = {
      url = "github:aristocratos/btop/main";
      flake = false;
    };
    catppuccin-btop = {
      url = "github:catppuccin/btop/main";
      flake = false;
    };
    catppuccin-neomutt = {
      url = "github:catppuccin/neomutt/main";
      flake = false;
    };
    diffnav = {
      url = "github:wthueb/diffnav/main";
      flake = false;
    };

    # deduped inputs
    flake-compat.url = "github:edolstra/flake-compat";
    systems.url = "github:nix-systems/default";
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      sops-nix,
      deploy-rs,
      flake-parts,
      treefmt-nix,
      disko,
      ...
    }@inputs:
    let
      packageSources = {
        alerter = ./packages/alerter.nix;
        bettermouse = ./packages/bettermouse.nix;
        keyboardcleantool = ./packages/keyboardcleantool.nix;
        plezy = ./packages/plezy.nix;
        skhd-zig = ./packages/skhd-zig;
        thaw = ./packages/thaw.nix;
      };

      nixpkgsConfig = {
        nixpkgs = {
          config.allowUnfree = true;
          overlays = (import ./overlays.nix { inherit inputs; }) ++ [ self.overlays.default ];
        };
      };

      homeConfig = username: {
        home-manager = {
          useGlobalPkgs = true;
          useUserPackages = true;
          users.${username}.imports = [ ./profiles/home ];
          extraSpecialArgs = { inherit inputs; };
        };
      };

      mkSystem = import ./lib/mkSystem.nix {
        inherit
          self
          inputs
          nixpkgsConfig
          homeConfig
          ;
      };
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ treefmt-nix.flakeModule ];

      flake = {
        darwinConfigurations.wil-mac = mkSystem {
          name = "wil-mac";
          system = "aarch64-darwin";
        };

        darwinConfigurations.work = mkSystem {
          name = "work";
          system = "aarch64-darwin";
          username = "whuebner";
          hostname = null;
        };

        nixosConfigurations.mbk = mkSystem {
          name = "mbk";
          system = "x86_64-linux";
        };

        nixosConfigurations.ida = mkSystem {
          name = "ida";
          system = "x86_64-linux";
        };

        nixosConfigurations.minecraft = mkSystem {
          name = "minecraft";
          system = "x86_64-linux";
        };

        nixosConfigurations.shell = mkSystem {
          name = "shell";
          system = "x86_64-linux";
        };

        nixosConfigurations.transcoder = mkSystem {
          name = "transcoder";
          system = "x86_64-linux";
        };

        nixosConfigurations.zipline = mkSystem {
          name = "zipline";
          system = "x86_64-linux";
        };

        nixosConfigurations.iso = nixpkgs.lib.nixosSystem {
          system = "x86_64-linux";

          modules = [
            "${nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-minimal.nix"
            {
              nix.settings.experimental-features = [
                "nix-command"
                "flakes"
              ];

              environment.systemPackages = [
                disko.packages.x86_64-linux.disko-install
              ];

              services.openssh = {
                enable = true;
                settings.PermitRootLogin = "prohibit-password";
              };

              users.users.root.openssh.authorizedKeys.keys = [
                "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEAlhysK1b0FyyN0XXKf8BR76UIZGHiVnMUPNjYmuJ6k wil@wil-mac"
              ];
            }
          ];
        };

        packages.x86_64-linux.iso = self.nixosConfigurations.iso.config.system.build.isoImage;

        homeConfigurations = {
          "wil@drake" = home-manager.lib.homeManagerConfiguration {
            pkgs = nixpkgs.legacyPackages.x86_64-linux;
            modules = [
              nixpkgsConfig
              {
                home = {
                  username = "wil";
                  homeDirectory = "/home/wil";
                };

                wthueb.gc.enable = true;
                wthueb.video.enable = true;
              }
              ./profiles/home
            ];
            extraSpecialArgs = { inherit inputs; };
          };

          "wil@nate" = home-manager.lib.homeManagerConfiguration {
            pkgs = nixpkgs.legacyPackages.x86_64-linux;
            modules = [
              nixpkgsConfig
              {
                home = {
                  username = "wil";
                  homeDirectory = "/home/wil";
                };

                wthueb.gc.enable = true;
                wthueb.video.enable = true;
              }
              ./profiles/home
            ];
            extraSpecialArgs = { inherit inputs; };
          };
        };

        deploy = {
          user = "root";

          nodes = {
            wil-mac = {
              hostname = "wil-mac";
              tempPath = "/private/tmp";
              profiles.system.path = deploy-rs.lib.aarch64-darwin.activate.darwin self.darwinConfigurations.wil-mac;
            };

            mbk = {
              hostname = "mbk";
              profiles.system.path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.mbk;
            };

            ida = {
              hostname = "ida";
              profiles.system.path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.ida;
            };

            minecraft = {
              hostname = "minecraft";
              profiles.system.path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.minecraft;
            };

            shell = {
              hostname = "shell";
              profiles.system.path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.shell;
            };

            transcoder = {
              hostname = "transcoder";
              profiles.system.path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.transcoder;
            };

            zipline = {
              hostname = "zipline";
              profiles.system.path = deploy-rs.lib.x86_64-linux.activate.nixos self.nixosConfigurations.zipline;
            };

            # drake = {
            #   hostname = "drake";
            #   profiles.home = {
            #     user = "wil";
            #     path = deploy-rs.lib.x86_64-linux.activate.home-manager self.homeConfigurations."wil@drake";
            #   };
            # };

            nate = {
              hostname = "nate";
              profiles.home = {
                user = "wil";
                path = deploy-rs.lib.x86_64-linux.activate.home-manager self.homeConfigurations."wil@nate";
              };
            };
          };
        };

        overlays.default = final: _: builtins.mapAttrs (_: path: final.callPackage path { }) packageSources;

        checks = builtins.mapAttrs (
          system: deployLib:
          deployLib.deployChecks self.deploy
          // {
            gc-pruning =
              nixpkgs.legacyPackages.${system}.callPackage ./modules/features/gc/prune-generations-test.nix
                { };
          }
          // nixpkgs.lib.optionalAttrs (system == "aarch64-darwin") {
            sketchybar-config = import ./modules/home/programs/sketchybar/test.nix {
              inherit (inputs.nix-darwin.lib) darwinSystem;
              inherit (home-manager.lib) homeManagerConfiguration;
              homeManagerModule = home-manager.darwinModules.default;
              inherit (self.darwinConfigurations.wil-mac) pkgs;
            };
            tcc = self.darwinConfigurations.wil-mac.pkgs.callPackage ./modules/darwin/security/tcc-test.nix {
              tccManager = self.darwinConfigurations.wil-mac.config.system.build.tccManager;
            };
          }
          //
            nixpkgs.lib.optionalAttrs
              (system == "aarch64-darwin" && self.darwinConfigurations.wil-mac.config.wthueb.keyboard.enable)
              {
                kanata-config = self.darwinConfigurations.wil-mac.config.system.build.kanataConfigCheck;
                skhd = self.darwinConfigurations.wil-mac.pkgs.skhd-zig;
              }
        ) deploy-rs.lib;
      };

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      perSystem =
        {
          pkgs,
          lib,
          system,
          ...
        }:
        {
          _module.args.pkgs = import nixpkgs (
            {
              inherit system;
            }
            // nixpkgsConfig.nixpkgs
          );

          packages = lib.filterAttrs (_: lib.meta.availableOn pkgs.stdenv.hostPlatform) (
            builtins.mapAttrs (name: _: pkgs.${name}) packageSources
          );

          devShells = {
            default = pkgs.mkShellNoCC {
              packages = [
                deploy-rs.packages.${pkgs.stdenv.hostPlatform.system}.default
                pkgs.unstable.nix-update
                pkgs.sops
                pkgs.grafana-alloy
              ];
            };

            powershell = pkgs.mkShell {
              packages = [
                pkgs.unstable.powershell
              ];
            };
          }
          // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
            sketchybar = import ./modules/features/desktop/sketchybar/dev-shell.nix {
              pkgs = import inputs.nixpkgs-darwin ({ inherit system; } // nixpkgsConfig.nixpkgs);
            };
          };

          treefmt = {
            projectRootFile = "flake.nix";

            programs.nixfmt.enable = true;
            programs.prettier = {
              enable = true;
              includes = [ "*.json" ];
            };
            programs.stylua.enable = true;

            settings.formatter.alloy = {
              command = lib.getExe pkgs.bash;
              options = [
                "-euc"
                ''
                  for file in "$@"; do
                    ${lib.getExe pkgs.grafana-alloy} fmt --write "$file"
                  done
                ''
                "--"
              ];
              includes = [ "*.alloy" ];
            };
          };
        };
    };
}
