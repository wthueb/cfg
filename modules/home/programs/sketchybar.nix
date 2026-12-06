{
  config,
  lib,
  ...
}:
let
  cfg = config.wthueb.programs.sketchybar;
  sketchybar = config.programs.sketchybar;
  hooks = {
    yabai = "Yabai window_focus and title_change events";
    skhd = "skhd mode labels on a skhd_status item";
    amphetamine = "Amphetamine status in the bar configuration";
  };
in
{
  options.wthueb.programs.sketchybar = {
    enable = lib.mkEnableOption "SketchyBar with shared bar height settings";
    height = lib.mkOption {
      type = lib.types.ints.positive;
      default = 32;
      description = "Bar height in pixels, passed as SKETCHYBAR_HEIGHT to the managed bar and used for Yabai's top reservation.";
    };
    managedServiceEnabled = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable && sketchybar.enable && sketchybar.service.enable;
      readOnly = true;
      internal = true;
    };
    integrations = lib.mapAttrs (_: hook: lib.mkEnableOption hook) hooks;
    activeIntegrations = lib.mapAttrs (
      _: hook: lib.mkEnableOption "active ${hook}" // { internal = true; }
    ) hooks;
  };

  config = {
    programs.sketchybar.enable = lib.mkIf cfg.enable true;

    launchd.agents.sketchybar.config.EnvironmentVariables.SKETCHYBAR_HEIGHT =
      lib.mkIf cfg.managedServiceEnabled (toString cfg.height);
  };
}
