{ ... }:
{
  routers = {
    tarr = {
      rule = "Host(`wi1.xyz`) && PathPrefix(`/tarr`)";
      service = "tarr";
      middlewares = [ "authelia" ];
    };
  };

  services.tarr.loadBalancer.servers = [ { url = "http://mbk:8790"; } ];
}
