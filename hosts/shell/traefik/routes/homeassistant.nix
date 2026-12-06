{ ... }:
{
  routers.homeassistant = {
    rule = "Host(`home.wi1.xyz`)";
    service = "homeassistant";
  };

  services.homeassistant.loadBalancer.servers = [ { url = "http://homeassistant:8123"; } ];
}
