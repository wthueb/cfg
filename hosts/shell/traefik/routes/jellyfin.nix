{ ... }:
{
  routers.jellyfin = {
    rule = "Host(`willsjellyfin.com`)";
    service = "jellyfin";
  };

  services.jellyfin.loadBalancer.servers = [ { url = "http://mbk:8096"; } ];
}
