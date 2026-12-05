{ config, lib, ... }:
{
  options.wthueb.programs.bash.enable =
    lib.mkEnableOption "Bash with the interactive Readline configuration";

  config = lib.mkIf config.wthueb.programs.bash.enable {
    programs = {
      bash = {
        enable = true;
        shellAliases = {
          ls = "ls --color=auto";
          grep = "grep --color=auto";
        };
        profileExtra = ''
          [[ -f ~/.profile.custom ]] && source ~/.profile.custom
        '';
      };
      readline = {
        enable = true;
        extraConfig = ''
          set editing-mode vi
          set keymap vi
          set show-mode-in-prompt on
          set vi-ins-mode-string \1\e[2 q\2
          set vi-cmd-mode-string \1\e[4 q\2

          set colored-stats On
          set completion-ignore-case On
          set completion-prefix-display-length 3
          set mark-symlinked-directories On
          set show-all-if-ambiguous On
          set show-all-if-unmodified On
          set visible-stats On
        '';
      };
    };
  };
}
