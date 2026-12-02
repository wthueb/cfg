{ config, lib, ... }:
{
  config = lib.mkIf config.wthueb.tailscale.enable {
    services.tailscale.enable = true;
    environment.etc."resolver/ts.net".enable = lib.mkForce false;
  };
}
