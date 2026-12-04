{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
  curl,
  pup,
  jq,
  nix-update,
  writeShellApplication,
}:
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "bettermouse";
  version = "1.7.9171";

  src = fetchurl {
    url = "https://better-mouse.com/wp-content/uploads/BetterMouse.${finalAttrs.version}.zip";
    hash = "sha256-Jfu0a8CVT63NRKsirz143Y/UxU0XABs+mxgaYLhRllA=";
  };

  sourceRoot = ".";

  nativeBuildInputs = [ unzip ];

  dontFixup = true;

  installPhase = ''
    runHook preInstall
    mkdir -p "$out/Applications"
    cp -r BetterMouse.app "$out/Applications/"
    runHook postInstall
  '';

  passthru.updateScript = lib.getExe (writeShellApplication {
    name = "update-bettermouse";
    runtimeInputs = [
      curl
      pup
      jq
      nix-update
    ];
    text = ''
      version=$(curl --fail --location --silent --show-error https://better-mouse.com/ \
        | pup 'a json{}' \
        | jq --exit-status --raw-output '
            [.[] | .href // empty
              | capture("^https://better-mouse\\.com/wp-content/uploads/BetterMouse\\.(?<version>[0-9]+(\\.[0-9]+)*)\\.zip$").version]
            | unique
            | if length == 1 then .[0] else error("Expected exactly one BetterMouse version") end
          ')
      nix-update --flake --version "$version" bettermouse
    '';
  });

  meta = {
    description = "Smooth scrolling, cursor control, and button remapping for macOS";
    homepage = "https://better-mouse.com";
    changelog = "https://better-mouse.com/version-${
      lib.replaceStrings [ "." ] [ "-" ] finalAttrs.version
    }/";
    license = lib.licenses.unfree;
    platforms = [ "aarch64-darwin" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
