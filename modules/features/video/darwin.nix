{
  config,
  lib,
  username,
  ...
}:
let
  cfg = config.wthueb.video;
in
{
  imports = [ ./options.nix ];

  home-manager.users.${username}.wthueb.video.enable = lib.mkDefault cfg.enable;
  wthueb.programs.filebot.enable = lib.mkIf cfg.enable true;
}
