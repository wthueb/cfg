{
  config,
  lib,
  username,
  ...
}:
{
  options.wthueb.programs.determinate-nix.enable = lib.mkEnableOption "Determinate Nix integration";

  config = lib.mkIf config.wthueb.programs.determinate-nix.enable {
    determinate.enable = true;

    environment.etc."determinate/config.json".text = ''
      {
        "garbageCollector": {
          "strategy": "automatic"
        }
      }
    '';

    nix.settings.trusted-users = [ username ];
  };
}
