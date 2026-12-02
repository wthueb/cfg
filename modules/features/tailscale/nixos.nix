{ config, lib, ... }:
{
  config = lib.mkIf config.wthueb.tailscale.enable {
    services.tailscale = {
      enable = true;
      useRoutingFeatures = "server";
    };

    networking.firewall = {
      trustedInterfaces = [ config.services.tailscale.interfaceName ];
      allowedUDPPorts = [ config.services.tailscale.port ];
    };

    services.openssh.extraConfig = lib.mkAfter ''
      Match Address 100.64.0.0/10
        PasswordAuthentication yes
    '';
  };
}
