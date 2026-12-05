{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.wthueb.programs.neomutt;
in
{
  options.wthueb.programs.neomutt = {
    enable = lib.mkEnableOption "NeoMutt with its themed configuration";
    package = lib.mkPackageOption pkgs "neomutt" { };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [ cfg.package ];

    xdg.configFile."neomutt/neomuttrc".text = ''
      set folder = ~/.mail
      set move = no
      source ${cfg.package}/share/neomutt/vim-keys/vim-keys.rc
      source ${inputs.catppuccin-neomutt}/neomuttrc
    '';
  };
}
