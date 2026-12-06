{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.wthueb.programs.sketchybar;
in
{
  options.wthueb.programs.sketchybar = {
    enable = lib.mkEnableOption "SketchyBar with its Lua configuration";
    height = lib.mkOption {
      type = lib.types.ints.positive;
      default = 32;
      description = "Bar height in pixels.";
    };
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile."sketchybar/bar_config.lua".text = ''
      return { height = ${toString cfg.height} }
    '';

    programs.sketchybar = {
      enable = pkgs.stdenv.isDarwin;
      configType = "lua";
      extraPackages = [ pkgs.yabai ];
      luaPackage = pkgs.lua5_5;
      sbarLuaPackage = pkgs.sbarlua;
      config = {
        source = ../../features/desktop/sketchybar/config;
        recursive = true;
      };
    };
  };
}
