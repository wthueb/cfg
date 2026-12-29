{
  config,
  lib,
  pkgs,
  username,
  ...
}:
let
  home = config.home-manager.users.${config.system.primaryUser}.home;
  logPath = name: "${config.users.users.${config.system.primaryUser}.home}/Library/Logs/${name}.log";
in
{
  wthueb.programs = {
    bash.enable = true;
    determinate-nix.enable = true;
    homebrew.enable = true;
  };
  wthueb.services.openssh.enable = true;

  users.users.${username} = {
    name = username;
    home = "/Users/${username}";
    # nushell is functionally the default shell, see ../modules/home/programs/nushell.nix
    shell = pkgs.nushell;
  };

  system = {
    primaryUser = username;

    replaceDependencies.replacements =
      assert lib.assertMsg (lib.versionOlder pkgs.curl.version "8.24.0")
        "Remove the curl graft: stable nixpkgs provides ${pkgs.curl.version}.";
      map (output: {
        oldDependency = pkgs.curl.${output};
        newDependency = pkgs.unstable.curl.${output};
      }) pkgs.curl.outputs;

    activationScripts.postActivation.text = lib.mkAfter ''
      /bin/launchctl config user path ${lib.escapeShellArg config.launchd.user.envVariables.PATH}
    '';

    activationScripts.power.text = lib.mkAfter ''
      /usr/bin/pmset -b displaysleep 30
      /usr/bin/pmset -c displaysleep 60
    '';

    defaults = {
      dock = {
        autohide = true;
        minimize-to-application = true;
        mru-spaces = false;
        orientation = "bottom";
        show-process-indicators = true;
        show-recents = false;
        tilesize = 48;
        wvous-tl-corner = 1; # disabled
        wvous-tr-corner = 1;
        wvous-bl-corner = 1;
        wvous-br-corner = 1;
      };

      loginwindow.GuestEnabled = false;

      CustomSystemPreferences = {
        "/Library/Preferences/com.apple.iokit.AmbientLightSensor"."Automatic Display Enabled" = false;
      };
    };
  };

  launchd.user.envVariables.PATH = [
    "${home.profileDirectory}/bin"
    "/run/current-system/sw/bin"
    "/usr/local/bin"
    "/usr/bin"
    "/bin"
    "/usr/sbin"
    "/sbin"
  ];

  launchd.user.agents.startup = {
    script = ''
      /System/Library/PrivateFrameworks/SystemAdministration.framework/Resources/activateSettings -u
      ${lib.getExe pkgs.defaultbrowser} browser
      /bin/launchctl setenv ELECTRON_NO_UPDATER 1
    '';
    serviceConfig = {
      RunAtLoad = true;
      StandardOutPath = logPath "startup";
      StandardErrorPath = logPath "startup";
    };
  };

  security.pam.services.sudo_local.touchIdAuth = true;

  wthueb.security.tcc.enable = lib.mkDefault true;
}
