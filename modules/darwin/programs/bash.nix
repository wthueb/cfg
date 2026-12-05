{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.wthueb.programs.bash.enable = lib.mkEnableOption "Bash with Darwin permission integration";

  config = lib.mkIf config.wthueb.programs.bash.enable {
    programs.bash.enable = true;
    wthueb.security.tcc.permissions = lib.mkIf config.wthueb.desktop.enable (
      lib.mkMerge [
        (lib.mkIf config.programs.bash.enable {
          accessibility = [ pkgs.runtimeShell ];
          contacts = [ pkgs.runtimeShell ];
        })
        (lib.mkIf config.wthueb.programs.amphetamine.installed {
          appleEvents = [
            {
              client = pkgs.runtimeShell;
              indirectObject = config.wthueb.programs.amphetamine.target;
            }
          ];
        })
      ]
    );
  };
}
