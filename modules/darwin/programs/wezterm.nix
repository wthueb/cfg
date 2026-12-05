{
  config,
  pkgs,
  lib,
  ...
}:
let
  homeManager = config.home-manager.users.${config.system.primaryUser};
  wezterm = homeManager.programs.wezterm;
  amphetamine = config.wthueb.programs.amphetamine;
  logPath = "${config.users.users.${config.system.primaryUser}.home}/Library/Logs/wezterm.log";
in
{
  options.wthueb.programs.wezterm.enable =
    lib.mkEnableOption "Darwin WezTerm package and mux integration";

  config = lib.mkIf config.wthueb.programs.wezterm.enable {
    home-manager.users.${config.system.primaryUser} = {
      wthueb.programs.wezterm.enable = lib.mkDefault true;
      programs.wezterm.package = pkgs.symlinkJoin {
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
        ++ lib.optional amphetamine.installed (gui // { indirectObject = amphetamine.target; });
      }
    );

    launchd.user.agents = lib.mkIf wezterm.enable {
      wezterm.serviceConfig = {
        StandardOutPath = logPath;
        StandardErrorPath = logPath;
        # using the home-manager profile path so the service doesn't get reloaded during upgrades
        Program = "${homeManager.home.profileDirectory}/bin/wezterm-mux-server";
        RunAtLoad = true;
        KeepAlive = true;
      };
    };
  };
}
