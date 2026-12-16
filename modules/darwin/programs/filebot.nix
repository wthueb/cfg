{ config, lib, ... }:
let
  home = config.home-manager.users.${config.system.primaryUser};
in
{
  config.homebrew.casks = lib.optional home.wthueb.programs.filebot.enable "filebot";
}
