{ ... }:
{
  routers.jdr = {
    rule = "Host(`jdr.wi1.xyz`)";
    service = "jdr";
  };

  services.jdr.loadBalancer.servers = [ { url = "http://jdr:5000"; } ];
}
