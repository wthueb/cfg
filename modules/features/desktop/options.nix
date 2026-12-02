{ lib, ... }:
{
  options.wthueb.desktop = {
    enable = lib.mkEnableOption "Desktop GUI applications";
    elgato = lib.mkEnableOption "Elgato applications";
    sketchybar.height = lib.mkOption {
      type = lib.types.ints.positive;
      default = 45;
      description = "SketchyBar height in pixels.";
    };
    personal = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to install personal applications.";
    };
  };
}
