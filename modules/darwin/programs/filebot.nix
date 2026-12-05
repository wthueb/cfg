{ config, lib, ... }:
{
  options.wthueb.programs.filebot.enable = lib.mkEnableOption "FileBot via Homebrew";

  config = lib.mkIf config.wthueb.programs.filebot.enable {
    homebrew.casks = [ "filebot" ];
    home-manager.users.${config.system.primaryUser}.wthueb.programs.filebot.enable = lib.mkDefault true;
  };
}
