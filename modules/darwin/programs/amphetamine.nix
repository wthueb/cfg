{ config, lib, ... }:
let
  cfg = config.wthueb.programs.amphetamine;
in
{
  options.wthueb.programs.amphetamine = {
    enable = lib.mkEnableOption "Amphetamine via the Mac App Store";
    installed = lib.mkOption {
      type = lib.types.bool;
      default = config.homebrew.enable && config.homebrew.masApps ? Amphetamine;
      readOnly = true;
      internal = true;
    };
    target = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = {
        identifier = "com.if.Amphetamine";
        path = "/Applications/Amphetamine.app";
      };
      readOnly = true;
      internal = true;
    };
  };

  config.homebrew.masApps = lib.mkIf cfg.enable { Amphetamine = 937984704; };
}
