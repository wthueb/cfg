{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.wthueb.desktop;
in
{
  config = lib.mkIf cfg.enable {
    xdg.configFile."sketchybar/bar_config.lua".text = ''
      return { height = ${toString cfg.sketchybar.height} }
    '';

    programs.sketchybar = {
      enable = pkgs.stdenv.isDarwin;
      configType = "lua";
      extraPackages = [ pkgs.yabai ];
      luaPackage = pkgs.lua5_5;
      sbarLuaPackage = pkgs.sbarlua;
      config = {
        source = ./config;
        recursive = true;
      };
    };
  };
}
