{
  self,
  inputs,
  config,
  lib,
  pkgs,
  username,
  ...
}:
let
  ida = self.nixosConfigurations.ida.config;
in
{
  boot.kernelPackages = pkgs.linuxPackagesFor (
    inputs.multiverse.multiverse.${pkgs.stdenv.hostPlatform.system}.version "linux_6_18" "6.18.54"
  );

  wthueb.programs.determinate-nix.enable = true;
  wthueb.services.openssh.enable = true;

  environment.systemPackages = with pkgs; [
    ethtool
    pciutils
  ];

  networking = {
    networkmanager.enable = true;
    firewall = {
      enable = true;

      allowedTCPPorts = [ ];
      allowedUDPPorts = [ ];

      extraCommands = ''
        iptables -A nixos-fw -p all -s 192.168.0.0/16 -j nixos-fw-accept
      '';
      extraStopCommands = ''
        iptables -D nixos-fw -p all -s 192.168.0.0/16 -j nixos-fw-accept || true
      '';
    };
  };

  time.timeZone = "America/New_York";

  i18n = {
    defaultLocale = "en_US.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "en_US.UTF-8";
      LC_IDENTIFICATION = "en_US.UTF-8";
      LC_MEASUREMENT = "en_US.UTF-8";
      LC_MONETARY = "en_US.UTF-8";
      LC_NAME = "en_US.UTF-8";
      LC_NUMERIC = "en_US.UTF-8";
      LC_PAPER = "en_US.UTF-8";
      LC_TELEPHONE = "en_US.UTF-8";
      LC_TIME = "en_US.UTF-8";
    };
  };

  console = {
    font = "ter-i20b";
    packages = [ pkgs.terminus_font ];
    keyMap = "us";
  };

  programs.nix-ld.enable = true;

  services.cron.enable = true;

  services.journald.extraConfig = ''
    MaxRetentionSec=3day
    MaxFileSec=1day
  '';

  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  wthueb.exporters.enable = true;
  wthueb.services.alloy = {
    enable = true;
    lokiUrl = "http://${ida.networking.hostName}:${toString ida.services.loki.configuration.server.http_listen_port}/loki/api/v1/push";
  };

  systemd.settings.Manager.RunTimeWatchdogSec = "30s";

  users.mutableUsers = false;

  users.users.${username} = {
    name = username;
    uid = 1000;
    home = "/home/${username}";
    isNormalUser = true;
    hashedPasswordFile = config.sops.secrets.wil-password.path;
    extraGroups = [
      "networkmanager"
      "wheel"
    ];
    shell = pkgs.nushell;
  };

  sops.secrets.wil-password = {
    sopsFile = ../secrets/users.yaml;
    neededForUsers = true;
  };

  services.getty.autologinUser = lib.mkForce username;

  security.sudo = {
    enable = true;
    wheelNeedsPassword = false;
  };
}
