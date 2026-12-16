{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.wthueb.programs.keyboardcleantool.enable =
    lib.mkEnableOption "KeyboardCleanTool with its accessibility permission";

  config = lib.mkIf config.wthueb.programs.keyboardcleantool.enable {
    home.packages = [ pkgs.keyboardcleantool ];
    wthueb.security.tcc.permissions.accessibility = [
      {
        client = "${pkgs.keyboardcleantool}/Applications/KeyboardCleanTool.app";
        bundleIdentifier = "com.hegenberg.KeyboardCleanTool";
      }
    ];
  };
}
