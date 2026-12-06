{
  config,
  lib,
  username,
  ...
}:
let
  cfg = config.wthueb.plex;
in
{
  options.wthueb.plex = {
    enable = lib.mkEnableOption "Plex host integration";
    openFirewall = lib.mkEnableOption "the Plex firewall exception for TCP port 32400";
  };

  config = lib.mkIf cfg.enable {
    wthueb.nas.shares.plex.path = "/volume1/plex";

    networking.firewall.allowedTCPPorts = lib.optional cfg.openFirewall 32400;

    users.groups.plex.gid = 5000;

    users.users.${username}.extraGroups = [ "plex" ];
  };
}
