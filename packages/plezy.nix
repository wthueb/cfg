{
  lib,
  stdenvNoCC,
  fetchurl,
  _7zz,
  curl,
  jq,
  nix-update,
  writeShellApplication,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "plezy";
  version = "3.0.0-beta.6";

  src = fetchurl {
    name = "plezy-${finalAttrs.version}.dmg";
    url = "https://github.com/edde746/plezy/releases/download/${finalAttrs.version}/plezy-macos.dmg";
    hash = "sha256-/Gt4G7izpLGlWVU9wl2VaRFnfDWZCX9VlHLHbq950ag=";
  };

  nativeBuildInputs = [ _7zz ];

  unpackCmd = "7zz x -snld -xr'!*:com.apple.*' $curSrc";
  sourceRoot = ".";

  dontConfigure = true;
  dontBuild = true;
  dontFixup = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/Applications"
    cp -R Plezy.app "$out/Applications/"
    runHook postInstall
  '';

  passthru.updateScript = lib.getExe (writeShellApplication {
    name = "update-plezy";
    runtimeInputs = [
      curl
      jq
      nix-update
    ];
    text = ''
      version=$(curl --fail --location --silent --show-error 'https://api.github.com/repos/edde746/plezy/releases?per_page=100' \
        | jq --exit-status --raw-output '
            [.[] | select(.draft | not)
              | select(any(.assets[]; .name == "plezy-macos.dmg"))]
            | max_by(.published_at)
            | .tag_name // error("No published macOS release found")
          ')
      nix-update --flake --version "$version" --no-src plezy
      nix-update --flake --version=skip plezy
    '';
  });

  meta = {
    description = "Native client for Plex, Jellyfin, and Emby";
    homepage = "https://github.com/edde746/plezy";
    changelog = "https://github.com/edde746/plezy/releases/tag/${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.darwin;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
