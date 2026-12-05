{ ... }:
{
  routers.jellyfin = {
    rule = "Host(`jellyfin.wi1.xyz`) || Host(`willsjellyfin.com`)";
    service = "jellyfin";
  };

  services.jellyfin.loadBalancer.servers = [ { url = "http://mbk:8096"; } ];
}
