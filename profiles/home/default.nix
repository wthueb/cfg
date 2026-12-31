{
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [ ../../modules/home ];

  config = lib.mkMerge [
    {
      programs.home-manager.enable = true;

      home.packages = with pkgs; [
        diffnav
        dig
        dua
        gcc
        jc
        nodejs
        openssh
        python3
        rbw
        sqlit-tui
        sqlite
        tree
        tree-sitter
        unzip
      ];

      programs = {
        bat.enable = true;
        btop = {
          enable = true;
          settings = {
            color_theme = "catppuccin";
            vim_keys = true;
            proc_per_core = true;
          };
          themes = {
            catppuccin = builtins.readFile "${inputs.catppuccin-btop}/themes/catppuccin_mocha.theme";
            nord = builtins.readFile "${inputs.btop}/themes/nord.theme";
          };
        };
        carapace.enable = true;
        fd.enable = true;
        fzf = {
          enable = true;
          changeDirWidget.nushell.command = "";
          fileWidget.nushell.command = "";
          historyWidget.nushell.command = "";
        };
        gh = {
          enable = true;
          extensions = [
            pkgs.gh-markdown-preview
          ];
        };
        git = {
          enable = true;
          includes = [ { path = ../../dotfiles/.config/git/config; } ];
          ignores = lib.splitString "\n" (
            lib.removeSuffix "\n" (builtins.readFile ../../dotfiles/.config/git/ignore)
          );
        };
        jq.enable = true;
        less = {
          enable = true;
          config = ''
            #command
            j forw-line
            k back-line
            l right-scroll
            h left-scroll

            / forw-search
            ? back-search
            n repeat-search
            N reverse-search

            f forw-screen
            b back-screen
            d forw-scroll
            u back-scroll
          '';
        };
        nix-index.enable = true;
        ripgrep.enable = true;
        starship.enable = true;
        tealdeer = {
          enable = true;
          settings = {
            updates = {
              auto_update = true;
            };
          };
        };
        tmux = {
          enable = true;
          keyMode = "vi";
          prefix = "C-b";
          focusEvents = true;
          mouse = true;
          baseIndex = 1;
          sensibleOnTop = true;
          extraConfig = ''
            # the PATH and such gets screwed on macos due to our bash -> nushell
            # startup stuff if we use a login shell in tmux
            set-option -g default-command "''${SHELL}"
          '';
          plugins = with pkgs.tmuxPlugins; [
            sensible
            resurrect
            {
              plugin = continuum;
              extraConfig = ''
                set -g @continuum-restore 'on'
                set -g @continuum-save-interval '5'
              '';
            }
            {
              plugin = catppuccin;
              extraConfig = ''
                set -g @catppuccin_flavor 'mocha'
              '';
            }
          ];
        };
        uv.enable = true;
        vivid = {
          enable = true;
          activeTheme = "catppuccin-mocha";
        };
      };

      home.shell.enableShellIntegration = true;

      wthueb = {
        programs = {
          bash.enable = true;
          direnv.enable = true;
          neomutt.enable = true;
          neovim.enable = true;
          nushell.enable = true;
        };
        services = {
          ssh-agent.enable = true;
        };
      };

      xdg.enable = true;
      home.preferXdgDirectories = true;

      home.file = import ../../lib/home-files.nix {
        inherit lib;
        exclude = [
          ".config/git"
          ".config/nushell"
          ".config/nvim"
          ".config/wezterm"
        ];
      };

      sops.age.keyFile = "${config.home.homeDirectory}/.config/sops/age/keys.txt";

      manual.manpages.enable = false;

      home.stateVersion = "26.05";
    }
    (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
      home.packages = [ pkgs.alerter ];

      wthueb.services = {
        bettermouse.enable = true;
        macshot.enable = true;
      };

      targets.darwin = {
        defaults = {
          NSGlobalDomain = {
            AppleInterfaceStyle = "Dark";
            AppleShowAllExtensions = true;
            KeyRepeat = 2;
            InitialKeyRepeat = 25;
            "com.apple.swipescrolldirection" = false;
            NSAutomaticSpellingCorrectionEnabled = false;
            NSAutomaticCapitalizationEnabled = false;
            NSAutomaticPeriodSubstitutionEnabled = false;
            SLSMenuBarUseBlurredAppearance = true;
          };

          "com.apple.finder" = {
            ShowPathBar = true;
            FXEnableExtensionChangeWarning = false;
          };

          "com.apple.desktopservices" = {
            DSDontWriteNetworkStores = true;
            DSDontWriteUSBStores = true;
          };

          "com.apple.AppleMultitouchTrackpad".Clicking = true;
          "com.apple.driver.AppleBluetoothMultitouch.trackpad".Clicking = true;
        };

        currentHostDefaults."com.apple.controlcenter".BatteryShowPercentage = true;
      };
    })
  ];
}
