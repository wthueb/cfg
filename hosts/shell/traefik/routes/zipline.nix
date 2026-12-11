{ self, ... }:
let
  zipline = self.nixosConfigurations.zipline.config;
  settings = zipline.services.zipline.settings;
in
{
  routers.zipline = {
    rule = "Host(`${settings.CORE_DEFAULT_DOMAIN}`)";
    entryPoints = [ "websecure" ];
    service = "zipline";
  };

  services.zipline.loadBalancer.servers = [
    { url = "http://${zipline.networking.hostName}:${toString settings.CORE_PORT}"; }
  ];
}
