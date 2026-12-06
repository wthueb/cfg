{ self, ... }:
let
  ida = self.nixosConfigurations.ida.config;
  server = ida.services.grafana.settings.server;
in
{
  routers.grafana = {
    rule = "Host(`${server.domain}`)";
    service = "grafana";
  };

  services.grafana.loadBalancer.servers = [
    { url = "http://${ida.networking.hostName}:${toString server.http_port}"; }
  ];
}
