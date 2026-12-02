{
  config,
  lib,
  pkgs,
  hostname,
  username,
  ...
}:
{
  networking.hostName = lib.mkIf (hostname != null) hostname;

  wthueb.gc.enable = lib.mkDefault true;

  home-manager.users.${username}.wthueb = lib.getAttrs (builtins.filter (
    n: builtins.hasAttr n config.wthueb
  ) (import ../lib/features.nix).names) config.wthueb;

  environment = {
    systemPackages = with pkgs; [
      bashInteractive
      curl
      diffutils
      fd
      file
      findutils
      git
      gnugrep
      gnused
      gnutar
      htop
      inetutils
      neovim
      nushell
      procps
      rsync
      unzip
      uutils-coreutils-noprefix
      wget
      zip
    ];
    shells = [
      pkgs.bashInteractive
      pkgs.nushell
    ];
    variables = {
      EDITOR = "nvim";
      VISUAL = "nvim";
    };
  };

  users.users.${username}.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEAlhysK1b0FyyN0XXKf8BR76UIZGHiVnMUPNjYmuJ6k wil@wil-mac"
  ];
}
