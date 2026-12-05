{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.wthueb.keyboard;
in
{
  config = lib.mkIf cfg.enable {
    wthueb.services.kanata = {
      enable = true;
      package = pkgs.kanata.override { withCmd = false; };
      config = builtins.readFile ../../../dotfiles/.config/kanata/kanata.kbd;
    };
  };
}
