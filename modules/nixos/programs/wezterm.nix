{
  config,
  lib,
  pkgs,
  username,
  ...
}:
{
  imports = [ ../../features/wezterm/options.nix ];

  config = lib.mkIf config.wthueb.programs.wezterm.muxServer.enable {
    home-manager.users.${username} =
      { config, ... }:
      {
        home.packages = lib.optional (!config.programs.wezterm.enable) pkgs.wezterm.headless;

        systemd.user.services.wezterm-mux-server = {
          Unit.Description = "WezTerm mux server";
          Service = {
            ExecStart = "${config.home.profileDirectory}/bin/wezterm-mux-server";
            Environment = [ "XDG_CONFIG_HOME=${config.xdg.configHome}" ];
            Restart = "on-failure";
          };
          Install.WantedBy = [ "default.target" ];
        };
      };
  };
}
