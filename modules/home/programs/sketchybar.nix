{
  config,
  lib,
  ...
}:
let
  cfg = config.wthueb.programs.sketchybar;
  bar = config.programs.sketchybar;
in
{
  options.wthueb.programs.sketchybar = {
    enable = lib.mkEnableOption "SketchyBar with a shared bar height";
    height = lib.mkOption {
      type = lib.types.ints.positive;
      description = "Bar height in pixels. Required for the managed SketchyBar agent and passed to it as SKETCHYBAR_HEIGHT.";
    };
    managedServiceEnabled = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable && bar.enable && bar.service.enable;
      description = "Whether the SketchyBar launch agent is enabled through this module.";
      readOnly = true;
      internal = true;
    };
  };

  config = {
    programs.sketchybar.enable = lib.mkIf cfg.enable true;

    launchd.agents.sketchybar.config.EnvironmentVariables.SKETCHYBAR_HEIGHT =
      lib.mkIf cfg.managedServiceEnabled (toString cfg.height);
  };
}
