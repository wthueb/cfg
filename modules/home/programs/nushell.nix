{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.wthueb.programs.nushell.enable =
    lib.mkEnableOption "Nushell with the interactive configuration and plugins";

  config = lib.mkIf config.wthueb.programs.nushell.enable {
    programs.nushell = {
      enable = true;
      loadSessionVariables = true;
      configFile.text = ''
        $env.NIXPKGS_ALLOW_UNFREE = 1

        def --wrapped pi [...args] {
          with-env { PATH: ($env.PATH | prepend '${config.home.profileDirectory}/bin') } {
            ^pi ...$args
          }
        }
      '';
      extraConfig = lib.mkOrder 1600 (builtins.readFile ../../../dotfiles/.config/nushell/config.nu);
      plugins = with pkgs.nushellPlugins; [
        formats
        #polars
        query
      ];
    };

    home.file = lib.mkMerge [
      (import ../../../lib/home-files.nix {
        inherit lib;
        prefix = ".config/nushell";
        exclude = [ ".config/nushell/config.nu" ];
      })
      (lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
        "${config.programs.nushell.configDir}/env.nu".text = lib.mkBefore ''
          let inherited_system_env = ($env.__NIX_DARWIN_SET_ENVIRONMENT_DONE? | is-not-empty)
          if $inherited_system_env or ($env.MANPATH? != null) {
            let system_paths = (
              ^/usr/libexec/path_helper -s
              | lines
              | parse --regex '^(?<name>PATH|MANPATH)="(?<value>.*)"; export (?:PATH|MANPATH);$'
              | transpose --header-row --as-record
            )
            if $inherited_system_env and ($system_paths.PATH? != null) {
              $env.PATH = ($system_paths.PATH | split row (char esep) | path expand --no-symlink | uniq)
            }
            if $system_paths.MANPATH? != null {
              $env.MANPATH = $system_paths.MANPATH
            }
          }
        '';
      })
    ];
  };
}
