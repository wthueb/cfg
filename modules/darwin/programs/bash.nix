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
    wthueb.security.tcc.permissions = lib.mkIf config.wthueb.desktop.enable {
      accessibility = [ pkgs.runtimeShell ];
      contacts = [ pkgs.runtimeShell ];
      appleEvents = lib.optional config.wthueb.programs.amphetamine.installed {
        client = pkgs.runtimeShell;
        indirectObject = config.wthueb.programs.amphetamine.target;
      };
    };
  };
}
