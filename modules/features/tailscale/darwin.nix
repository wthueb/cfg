{ config, lib, ... }:
{
  imports = [ ./options.nix ];

  config = lib.mkIf config.wthueb.services.tailscale.enable {
    services.tailscale.enable = true;
    environment.etc."resolver/ts.net".enable = lib.mkForce false;
  };
}
