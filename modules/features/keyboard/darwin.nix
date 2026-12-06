{
  config,
  lib,
  username,
  ...
}:
let
  cfg = config.wthueb.keyboard;
in
{
  imports = [
    ./kanata.nix
    ./options.nix
  ];

  config = {
    home-manager.users.${username}.wthueb.keyboard = {
      enable = lib.mkDefault cfg.enable;
      yabaiBindings = lib.mkDefault config.wthueb.services.yabai.enable;
    };

    assertions = [
      {
        assertion = !cfg.enable || config.wthueb.desktop.enable;
        message = "wthueb.keyboard requires wthueb.desktop.enable";
      }
    ];
  };
}
