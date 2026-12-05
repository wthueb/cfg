{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.wthueb.desktop;
  homeManager = config.home-manager.users.${config.system.primaryUser};
  wezterm = homeManager.programs.wezterm;
  amphetamineInstalled = config.homebrew.enable && config.homebrew.masApps ? Amphetamine;
  amphetamine = {
    identifier = "com.if.Amphetamine";
    path = "/Applications/Amphetamine.app";
  };
  logPath = name: "${config.users.users.${config.system.primaryUser}.home}/Library/Logs/${name}.log";
  logConfig = name: {
    StandardOutPath = logPath name;
    StandardErrorPath = logPath name;
  };
in
{
  imports = [
    ./yabai.nix
    ../keyboard
  ];

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        home-manager.users.${config.system.primaryUser}.programs.wezterm.package = pkgs.symlinkJoin {
          name = "wezterm-gui-path-${pkgs.wezterm.version}";
          paths = [ pkgs.wezterm ];
          nativeBuildInputs = [
            pkgs.makeBinaryWrapper
            pkgs.rcodesign
          ];
          postBuild = ''
            app="$out/Applications/WezTerm.app"
            rm -rf "$app"
            cp -R ${pkgs.wezterm}/Applications/WezTerm.app "$app"
            chmod -R u+w "$app"

            wrapProgram "$app/Contents/MacOS/wezterm-gui" \
              --prefix PATH : ${lib.escapeShellArg config.launchd.user.envVariables.PATH}
            rcodesign sign "$app"

            for executable in wezterm wezterm-gui wezterm-mux-server strip-ansi-escapes; do
              ln -sfn "$app/Contents/MacOS/$executable" "$out/bin/$executable"
            done
          '';
          inherit (pkgs.wezterm) meta;
        };

        wthueb.security.tcc.permissions = lib.mkIf wezterm.enable (
          let
            gui = {
              client = "${wezterm.package}/Applications/WezTerm.app";
              bundleIdentifier = "com.github.wez.wezterm";
            };
            mux = lib.getExe' wezterm.package "wezterm-mux-server";
            systemEvents = {
              identifier = "com.apple.systemevents";
              path = "/System/Library/CoreServices/System Events.app";
            };
          in
          {
            accessibility = [ gui ];
            screenCapture = [ gui ];
            photos = [ mux ];
            appleEvents = [
              {
                client = mux;
                indirectObject = systemEvents;
              }
              (gui // { indirectObject = systemEvents; })
            ]
            ++ lib.optional amphetamineInstalled (gui // { indirectObject = amphetamine; });
          }
        );

        launchd.user.agents = lib.mkIf wezterm.enable {
          wezterm.serviceConfig = logConfig "wezterm" // {
            # using the home-manager profile path so the service doesn't get reloaded during upgrades
            Program = "${homeManager.home.profileDirectory}/bin/wezterm-mux-server";
            RunAtLoad = true;
            KeepAlive = true;
          };
        };
      }
      {
        environment.systemPackages = with pkgs; [
          iina
          keyboardcleantool
        ];
        wthueb.security.tcc.permissions.accessibility = [
          {
            client = "${pkgs.keyboardcleantool}/Applications/KeyboardCleanTool.app";
            bundleIdentifier = "com.hegenberg.KeyboardCleanTool";
          }
        ];

        homebrew = {
          masApps = {
            "Amphetamine" = 937984704;
          }
          // lib.optionalAttrs cfg.personal {
            "Bitwarden" = 1352778147;
            "WhatsApp Messenger" = 310633997;
          };

          casks = [
            "cleanshot" # not in nixpkgs
            "macfuse" # not in nixpkgs
            "mouseless" # no aarch64-darwin
          ]
          ++ lib.optionals cfg.personal [
            "lyn"
            "steam"
          ]
          ++ lib.optionals cfg.elgato [
            "elgato-stream-deck"
            "elgato-wave-link"
          ];
        };

        wthueb.security.tcc.permissions.appleEvents = lib.mkIf amphetamineInstalled [
          {
            client = pkgs.runtimeShell;
            indirectObject = amphetamine;
          }
        ];

        launchd.user.agents.mouseless.serviceConfig = logConfig "mouseless" // {
          Program = "/Applications/Mouseless.app/Contents/MacOS/mouseless";
          RunAtLoad = true;
          KeepAlive = true;
        };
      }
    ]
  );
}
