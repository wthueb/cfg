{
  config,
  lib,
  pkgs,
  username,
  ...
}:
let
  logPath = name: "${config.users.users.${config.system.primaryUser}.home}/Library/Logs/${name}.log";
in
{
  imports =
    (import ../../lib/module-imports.nix { directory = ./.; })
    ++ (import ../../lib/features.nix).importsFor "darwin";

  determinateNix = {
    enable = true;

    determinateNixd = {
      builder.state = "enabled";
      garbageCollector.strategy = "automatic";
    };

    customSettings.trusted-users = [ username ];
  };

  users.users.${username} = {
    name = username;
    home = "/Users/${username}";
    # nushell is functionally the default shell, see home/nu.nix
    shell = pkgs.nushell;
  };

  programs.bash.enable = true;

  environment.etc."ssh/sshd_config.d/150-login-path.conf".text =
    let
      home = config.home-manager.users.${config.system.primaryUser}.home;

      path = lib.concatStringsSep ":" (home.sessionPath ++ [ config.environment.systemPath ]);

      # environment.systemPath holds literal $HOME/$USER which SetEnv doesn't expand
      user = config.system.primaryUser;
      fullPath = builtins.replaceStrings [ "$HOME" "$USER" ] [ home.homeDirectory user ] path;
    in
    ''
      SetEnv PATH=${fullPath}
    '';

  system = {
    primaryUser = username;
    activationScripts.postActivation.text = lib.mkAfter ''
      /bin/launchctl config user path ${lib.escapeShellArg config.launchd.user.envVariables.PATH}
    '';

    activationScripts.power.text = lib.mkAfter ''
      /usr/bin/pmset -b displaysleep 30
      /usr/bin/pmset -c displaysleep 60
    '';

    defaults = {
      controlcenter.BatteryShowPercentage = true;

      dock = {
        autohide = true;
        minimize-to-application = true;
        mru-spaces = false;
        orientation = "bottom";
        show-process-indicators = true;
        show-recents = false;
        tilesize = 48;
        wvous-tl-corner = 1; # disabled
        wvous-tr-corner = 1; # disabled
        wvous-bl-corner = 1; # disabled
        wvous-br-corner = 1; # disabled
      };

      finder = {
        AppleShowAllExtensions = true;
        ShowPathbar = true;
        FXEnableExtensionChangeWarning = false;
      };

      loginwindow.GuestEnabled = false;
      trackpad.Clicking = true;

      NSGlobalDomain = {
        _HIHideMenuBar = true;

        AppleInterfaceStyle = "Dark";

        KeyRepeat = 2;
        InitialKeyRepeat = 25;

        "com.apple.swipescrolldirection" = false; # disable "natural" scrolling

        NSAutomaticSpellingCorrectionEnabled = false;
        NSAutomaticCapitalizationEnabled = false;
        NSAutomaticPeriodSubstitutionEnabled = false;
      };

      CustomSystemPreferences = {
        NSGlobalDomain.SLSMenuBarUseBlurredAppearance = true;

        "com.apple.desktopservices" = {
          DSDontWriteNetworkStores = true;
          DSDontWriteUSBStores = true;
        };

        "/Library/Preferences/com.apple.iokit.AmbientLightSensor"."Automatic Display Enabled" = false;
      };
    };
  };

  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = true;
      upgrade = true;
      cleanup = "zap"; # remove all formulae not listed
    };

    taps = [ "vjeantet/tap" ];
    brews = [
      "mas"
      "vjeantet/tap/alerter"
    ];
  };

  launchd.user.envVariables.PATH = [
    "/etc/profiles/per-user/${config.system.primaryUser}/bin"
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

  home-manager.users.${username}.home = {
    sessionPath = lib.optional config.homebrew.enable (config.homebrew.prefix + "/bin");
  };

  security.pam.services.sudo_local.touchIdAuth = true;
}
