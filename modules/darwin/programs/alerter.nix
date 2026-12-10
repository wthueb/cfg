{ config, lib, ... }:
{
  options.wthueb.programs.alerter.enable = lib.mkEnableOption "Alerter via Homebrew";

  config = lib.mkIf config.wthueb.programs.alerter.enable {
    homebrew = {
      taps = [ "vjeantet/tap" ];
      brews = [ "vjeantet/tap/alerter" ];
    };
  };
}
