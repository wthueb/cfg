{ inputs }:
[
  (
    final: prev:
    prev.lib.optionalAttrs prev.stdenv.hostPlatform.isLinux {
      linuxPackages = final.linuxPackagesFor (
        inputs.multiverse.multiverse.${prev.stdenv.hostPlatform.system}.version "linux_6_18" "6.18.71"
      );
    }
  )
  (
    final: prev:
    let
      unstable = import inputs.nixpkgs-unstable {
        system = final.stdenv.hostPlatform.system;
        config.allowUnfree = true;
      };

      unstableUntil =
        name: minimumVersion:
        let
          stableVersion = prev.${name}.version or null;
        in
        assert prev.lib.assertMsg
          (stableVersion == null || prev.lib.versionOlder stableVersion minimumVersion)
          "Remove the ${name} overlay: stable nixpkgs provides ${stableVersion} (minimum required: ${minimumVersion}).";
        unstable.${name};
    in
    {
      inherit unstable;

      # bleeding edge
      inherit (unstable)
        carapace
        neovim
        nil
        nushell
        nushellPlugins
        raycast
        starship
        ;

      cadvisor = unstableUntil "cadvisor" "0.57.0";
      macshot = unstableUntil "macshot" "4.4.0";
      nix = unstableUntil "nix" "2.36.1"; # needed for curl 8.23.0 avoidance in work host

      diffnav = unstable.diffnav.overrideAttrs (old: {
        version = "custom-${inputs.diffnav.shortRev}";
        src = inputs.diffnav;
      });

      sketchybar = import ./packages/sketchybar unstable.sketchybar;

      yabai = unstable.yabai.overrideAttrs (
        finalAttrs: old: {
          version = "7.14.0";

          src = final.fetchFromGitHub {
            owner = "Christian-SC26";
            repo = "yabai";
            tag = "v${finalAttrs.version}";
            hash = "sha256-H0gu99V+ofIXcNIKmmiMqI9eR1NO/NxgP7H1Q+MF4Zs=sha256-lJXYSvRKCFLLqMBGS58sdEYyCatNJ3shP2NCCQcbN0w=";
          };

          meta = old.meta // {
            homepage = "https://github.com/Christian-SC26/yabai";
            changelog = "https://github.com/Christian-SC26/yabai/blob/v${finalAttrs.version}/CHANGELOG.md";
          };
        }
      );
    }
  )
  (final: prev: {
    # web.archive.org can be flaky
    filebot = prev.filebot.overrideAttrs (old: {
      src = final.fetchurl {
        url = "https://get.filebot.net/filebot/FileBot_${old.version}/FileBot_${old.version}-portable.tar.xz";
        hash = old.src.outputHash;
      };
    });
  })
  (final: prev: {
    llama-cpp = prev.llama-cpp.overrideAttrs (
      old:
      prev.lib.optionalAttrs (old.version == "1.0.0") {
        patches = (old.patches or [ ]) ++ [
          (final.fetchpatch {
            url = "https://github.com/ggml-org/llama.cpp/commit/a8f8294c45076538f4509754e4c79fc51a1a486b.patch";
            hash = "sha256-f+qpLE2ZI1pqHcPRWXE4jRXu13fFwRVZRvdamIGOf6Y=";
          })
        ];
      }
    );
  })
]
