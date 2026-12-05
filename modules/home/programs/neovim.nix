{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.wthueb.programs.neovim;
in
{
  options.wthueb.programs.neovim = {
    enable = lib.mkEnableOption "Neovim with its Lua configuration";
    package = lib.mkPackageOption pkgs "neovim" { };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];

    home.file = import ../../../lib/home-files.nix {
      inherit lib;
      prefix = ".config/nvim";
    };
    home.sessionVariables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };
  };
}
