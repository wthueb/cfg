{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
  curl,
  jq,
  gnused,
  nix-update,
  writeShellApplication,
}:
stdenvNoCC.mkDerivation {
  pname = "keyboardcleantool";
  version = "9.0";

  src = fetchurl {
    url = "https://folivora.ai/releases/KeyboardCleanTool9.zip";
    hash = "sha256-xWzZ+2KPEVyBC9jOluORf2YP2GWHMFqRcosTRIF1Rsw=";
  };

  sourceRoot = ".";

  nativeBuildInputs = [ unzip ];

  installPhase = ''
    runHook preInstall
    rm -f KeyboardCleanTool.app/Contents/Resources/._rot.png
    mkdir -p $out/Applications
    cp -r KeyboardCleanTool.app $out/Applications/
    runHook postInstall
  '';

  passthru.updateScript = lib.getExe (writeShellApplication {
    name = "update-keyboardcleantool";
    runtimeInputs = [
      curl
      jq
      gnused
      nix-update
    ];
    text = ''
      metadata=$(curl --fail --silent --show-error https://formulae.brew.sh/api/cask/keyboardcleantool.json)
      version=$(jq --exit-status --raw-output '.version' <<< "$metadata")
      url=$(jq --exit-status --raw-output '.url | select(type == "string" and startswith("https://")) | @json' <<< "$metadata" \
        | sed 's/[\\&|]/\\&/g')
      nix-update --flake --version "$version" --no-src keyboardcleantool
      sed -i "s|^    url = .*;|    url = $url;|" packages/keyboardcleantool.nix
      nix-update --flake --version=skip keyboardcleantool
    '';
  });

  meta = {
    description = "Blocks all Keyboard and TouchBar input";
    homepage = "https://folivora.ai/keyboardcleantool";
    license = lib.licenses.unfree;
    platforms = lib.platforms.darwin;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
