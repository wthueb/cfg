{ ... }:
let
  host = "Host(`paste.wi1.xyz`)";
  read = "(Method(`GET`) || Method(`HEAD`))";
  id = "[A-Za-z0-9+-]{6}([A-Za-z0-9+-]{5})?";
  paste = "${id}([.][^/]+)?";
  router = {
    entryPoints = [ "websecure" ];
    service = "wastebin";
    middlewares = [ "wastebin-no-cache" ];
  };
in
{
  routers = {
    wastebin-editor = router // {
      rule = "${host} && ((${read} && Path(`/`)) || (Method(`POST`) && Path(`/new`)))";
      middlewares = router.middlewares ++ [ "authelia" ];
    };

    wastebin-public = router // {
      rule = "${host} && (${
        builtins.concatStringsSep " || " [
          "(${read} && !Path(`/`))"
          "(Method(`POST`) && PathRegexp(`^/((md/)?${paste}|delete/${id})$`))"
          "(Method(`DELETE`) && PathRegexp(`^/${id}$`))"
        ]
      })";
    };
  };

  middlewares.wastebin-no-cache.headers.customResponseHeaders.Cache-Control = "private, no-store";

  services.wastebin.loadBalancer.servers = [ { url = "http://mbk:8088"; } ];
}
