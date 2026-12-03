{
  config,
  pkgs,
  lib,
  ...
}:
let
  cfg = config.wthueb.desktop;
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

  config = lib.mkIf cfg.enable {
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

    wthueb.security.tcc =
      let
        weztermPackage = config.home-manager.users.${config.system.primaryUser}.programs.wezterm.package;
        weztermMuxServer = lib.getExe' weztermPackage "wezterm-mux-server";
      in
      {
        enable = true;

        permissions = {
          accessibility = [
            pkgs.runtimeShell
            (lib.getExe pkgs.yabai)
          ];

          contacts = [ pkgs.runtimeShell ];
          photos = [ weztermMuxServer ];

          appleEvents = [
            {
              client = weztermMuxServer;
              indirectObject = {
                identifier = "com.apple.systemevents";
                path = "/System/Library/CoreServices/System Events.app";
              };
            }
          ];
        };
      };

    environment.systemPackages = with pkgs; [
      iina
      keyboardcleantool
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
        "bettermouse" # not in nixpkgs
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

    launchd.user.agents = {
      mouseless.serviceConfig = logConfig "mouseless" // {
        Program = "/Applications/Mouseless.app/Contents/MacOS/mouseless";
        RunAtLoad = true;
        KeepAlive = true;
      };

      wezterm.serviceConfig = logConfig "wezterm" // {
        # Program = lib.getExe' config.home-manager.users.wil.programs.wezterm.package "wezterm-mux-server";
        # using the home-manager profile path so the service doesn't get reloaded during upgrades
        Program = "/etc/profiles/per-user/${config.system.primaryUser}/bin/wezterm-mux-server";
        RunAtLoad = true;
        KeepAlive = true;
      };
    };
  };
}
