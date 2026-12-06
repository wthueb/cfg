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
  wthueb.services.yabai = lib.mkIf (cfg.managedServiceEnabled && yabaiEnabled) {
    extraPackages = [ bar.package ];
    signals = ''
      yabai -m signal --add event=window_focused action="sketchybar --trigger window_focus"
      yabai -m signal --add event=window_title_changed active=yes action="sketchybar --trigger title_change"
    '';
    externalBarHeight = cfg.height;
  };

  home-manager.users.${username} =
    { config, ... }:
    let
      barServiceEnabled = config.wthueb.programs.sketchybar.managedServiceEnabled;
    in
    {
      wthueb.programs.sketchybar.integrations = {
        yabai = lib.mkIf (barServiceEnabled && yabaiEnabled) true;
        amphetamine = lib.mkIf (barServiceEnabled && amphetamineInstalled) true;
      };
      programs.sketchybar.extraPackages = lib.mkIf (barServiceEnabled && yabaiEnabled) [ yabai.package ];
    };
}
