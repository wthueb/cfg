{ config, lib, ... }:
let
  cfg = config.wthueb.keyboard;
in
{
  imports = [
    ./kanata.nix
  ];

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = config.wthueb.desktop.enable;
        message = "wthueb.keyboard requires wthueb.desktop.enable";
      }
    ];
  };
}
