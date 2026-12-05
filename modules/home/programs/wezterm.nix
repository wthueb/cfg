{ config, lib, ... }:
{
  options.wthueb.programs.wezterm = {
    enable = lib.mkEnableOption "WezTerm";
    linkConfig = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Link the WezTerm Lua configuration, including on homes that do not install WezTerm.";
    };
  };

  config = {
    programs.wezterm.enable = lib.mkIf config.wthueb.programs.wezterm.enable true;
    home.file = lib.mkIf config.wthueb.programs.wezterm.linkConfig (
      import ../../../lib/home-files.nix {
        inherit lib;
        prefix = ".config/wezterm";
      }
    );
  };
}
