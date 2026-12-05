{ config, lib, ... }:
{
  options.wthueb.services.openssh.enable = lib.mkEnableOption "the system OpenSSH integration";

  config = lib.mkIf config.wthueb.services.openssh.enable {
    services.openssh = {
      enable = true;
      settings = {
        PermitRootLogin = "no";
      };
      # only allow PasswordAuthentication on local network
      extraConfig = ''
        PasswordAuthentication no

        Match Address 10.0.0.0/8,172.16.0.0/12,192.168.0.0/16
          PasswordAuthentication yes
      '';
    };
  };
}
