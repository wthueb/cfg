{ config, lib, ... }:
let
  home = config.home-manager.users.${config.system.primaryUser}.home;
in
{
  options.wthueb.services.openssh.enable = lib.mkEnableOption "the system OpenSSH integration";

  config = lib.mkIf config.wthueb.services.openssh.enable {
    environment.etc."ssh/sshd_config.d/150-login-path.conf".text =
      let
        path = lib.concatStringsSep ":" (home.sessionPath ++ [ config.environment.systemPath ]);

        # environment.systemPath holds literal $HOME/$USER which SetEnv doesn't expand
        user = config.system.primaryUser;
        fullPath = builtins.replaceStrings [ "$HOME" "$USER" ] [ home.homeDirectory user ] path;
      in
      ''
        SetEnv PATH=${fullPath}
      '';
  };
}
