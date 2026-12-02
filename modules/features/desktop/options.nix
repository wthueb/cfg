{ lib, ... }:
{
  options.wthueb.desktop = {
    enable = lib.mkEnableOption "Desktop GUI applications";
    elgato = lib.mkEnableOption "Elgato applications";
    personal = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to install personal applications.";
    };
  };
}
