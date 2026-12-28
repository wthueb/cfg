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
      loadSessionVariables = false;
      configDir = "${config.xdg.configHome}/nushell/nix";
      configFile.text = ''
        let vars = (
          ${lib.getExe pkgs.bashInteractive} -lic ${lib.getExe' pkgs.uutils-coreutils-noprefix "env"}
          | lines
          | parse --regex '^(?<name>[^=]+)=(?<value>.*)$'
          | where name !~ '^(_|FILE_PWD|PWD|OLDPWD|SHELL|SHLVL|CURRENT_FILE|STARSHIP_SESSION_KEY|PROMPT_COMMAND.*|PROMPT.*INDICATOR)$'
          | reduce --fold {} {|row, acc| $acc | upsert $row.name $row.value }
          | update PATH { split row (char esep) | path expand --no-symlink | uniq }
        )
        load-env $vars

        $env.NIXPKGS_ALLOW_UNFREE = 1

        def --wrapped pi [...args] {
          with-env { PATH: ($env.PATH | prepend '${config.home.profileDirectory}/bin') } {
            ^pi ...$args
          }
        }
      '';
      plugins = with pkgs.nushellPlugins; [
        formats
        #polars
        query
      ];
    };

    home.file =
      (import ../../../lib/home-files.nix {
        inherit lib;
        prefix = ".config/nushell";
      })
      // {
        "${config.xdg.configHome}/nushell/plugin.msgpackz".source =
          config.lib.file.mkOutOfStoreSymlink "${config.programs.nushell.configDir}/plugin.msgpackz";
      };
  };
}
