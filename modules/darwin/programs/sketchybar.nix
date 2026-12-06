{
  config,
  lib,
  username,
  ...
}:
let
  home = config.home-manager.users.${username};
  cfg = home.wthueb.programs.sketchybar;
  bar = home.programs.sketchybar;
  yabai = config.services.yabai;
  yabaiEnabled = config.wthueb.services.yabai.enable;
  amphetamineInstalled = config.wthueb.programs.amphetamine.installed;
in
{
  wthueb.services.yabai = {
    externalBarHeight = lib.mkIf (cfg.managedServiceEnabled && yabaiEnabled) cfg.height;
    extraPackages = lib.optional cfg.activeIntegrations.yabai bar.package;
    signals = lib.mkIf cfg.activeIntegrations.yabai ''
      yabai -m signal --add event=window_focused action="sketchybar --trigger window_focus"
      yabai -m signal --add event=window_title_changed active=yes action="sketchybar --trigger title_change"
    '';
  };

  home-manager.users.${username} = {
    wthueb.programs.sketchybar.activeIntegrations = {
      yabai = cfg.managedServiceEnabled && cfg.integrations.yabai && yabaiEnabled;
      amphetamine = cfg.managedServiceEnabled && cfg.integrations.amphetamine && amphetamineInstalled;
    };
    programs.sketchybar.extraPackages = lib.optional cfg.activeIntegrations.yabai yabai.package;
  };
}
