{ ... }:
{
  routers.homarr = {
    rule = "Host(`wi1.xyz`)";
    service = "homarr";
    priority = 1;
  };

  services.homarr.loadBalancer.servers = [ { url = "http://mbk:7575"; } ];
}
