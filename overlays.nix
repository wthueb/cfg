{ inputs }:
[
  (
    final: _:
    let
      unstable = import inputs.nixpkgs-unstable {
        system = final.stdenv.hostPlatform.system;
        config.allowUnfree = true;
      };
    in
    {
      inherit (unstable) # bleeding edge
        carapace
        neovim
        nil
        nushell
        nushellPlugins
        raycast
        sketchybar
        starship
        wezterm
        yabai
        ;

      inherit (unstable) # compatibility reasons
        cadvisor # 0.57.0+
        grafana-loki # 3.7.10+
        macshot # 4.4.0+
        zig_0_17
        zipline # CVE fixes
        ;

      swiftPackages_6 = unstable.swiftPackages;

      diffnav = unstable.diffnav.overrideAttrs (old: {
        version = "custom-${inputs.diffnav.shortRev}";
        src = inputs.diffnav;
      });
    }
  )
  (final: prev: {
    yabai = prev.yabai.overrideAttrs (
      finalAttrs: old: {
        version = "7.11.1";

        src = final.fetchFromGitHub {
          owner = "Christian-SC26";
          repo = "yabai";
          tag = "v${finalAttrs.version}";
          hash = "sha256-lJXYSvRKCFLLqMBGS58sdEYyCatNJ3shP2NCCQcbN0w=";
        };

        meta = old.meta // {
          homepage = "https://github.com/Christian-SC26/yabai";
          changelog = "https://github.com/Christian-SC26/yabai/blob/v${finalAttrs.version}/CHANGELOG.md";
        };
      }
    );
  })
  (_: prev: {
    sketchybar = import ./packages/sketchybar prev.sketchybar;
  })
  (final: prev: {
    # web.archive.org tweaks out sometimes
    filebot = prev.filebot.overrideAttrs (old: {
      src = final.fetchurl {
        url = "https://get.filebot.net/filebot/FileBot_${old.version}/FileBot_${old.version}-portable.tar.xz";
        hash = old.src.outputHash;
      };
    });
  })
]
