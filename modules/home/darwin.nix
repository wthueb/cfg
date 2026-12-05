{
  lib,
  pkgs,
  ...
}:
{
  options.wthueb.security.tcc.permissions =
    (import ../../lib/tcc-permissions.nix { inherit lib; })
    // {
      internal = true;
    };

  config = lib.mkIf pkgs.stdenv.isDarwin {
    wthueb.services.bettermouse.enable = true;

    targets.darwin = {
      defaults = {
        NSGlobalDomain = {
          _HIHideMenuBar = true;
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
  };
}
