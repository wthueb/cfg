{
  lib,
  stdenvNoCC,
  fetchurl,
  _7zz,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "plezy";
  version = "3.0.0-beta.4";

  src = fetchurl {
    name = "plezy-${finalAttrs.version}.dmg";
    url = "https://github.com/edde746/plezy/releases/download/${finalAttrs.version}/plezy-macos.dmg";
    hash = "sha256-1K8ZCgOya5TMXlFQbsc9JKDkzcdYiuGcvr/2Y4hfk9A=";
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

  meta = {
    description = "Native client for Plex, Jellyfin, and Emby";
    homepage = "https://github.com/edde746/plezy";
    changelog = "https://github.com/edde746/plezy/releases/tag/${finalAttrs.version}";
    license = lib.licenses.gpl3Only;
    platforms = lib.platforms.darwin;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
