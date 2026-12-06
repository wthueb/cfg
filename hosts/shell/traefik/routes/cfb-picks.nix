{ ... }:
{
  routers.cfb-picks = {
    rule = "Host(`cfb-picks.wi1.xyz`)";
    service = "cfb-picks";
  };

  services.cfb-picks.loadBalancer.servers = [ { url = "http://mbk:8001"; } ];
}
