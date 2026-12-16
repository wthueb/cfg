{
  lib,
  fetchFromGitHub,
  nix-update,
  swiftPackages_6,
  writeShellScript,
}:
let
  inherit (swiftPackages_6)
    fetchSwiftPMDeps
    stdenv
    swift
    swiftpm
    ;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "alerter";
  version = "26.5";

  src = fetchFromGitHub {
    owner = "vjeantet";
    repo = "alerter";
    tag = "v${finalAttrs.version}";
    hash = "sha256-+RA2776nIOcJgatHF4SdqrN7EABfD6Gd/ASv9vKnF6o=";
  };

  nativeBuildInputs = [
    swift
    swiftpm
  ];

  swiftpmDeps = fetchSwiftPMDeps {
    inherit (finalAttrs) pname version src;
    hash = "sha256-hFltpEoPzFXDz1phjChwFVQFbNuYes5ge50qjFL9j2Q=";
  };

  installPhase = ''
    runHook preInstall

    binPath="$(swiftpmBinPath)"
    install -Dm755 "$binPath/alerter" "$out/bin/alerter"
    cp -R "$binPath/Alerter_alerter.bundle" "$out/bin/"

    runHook postInstall
  '';

  doInstallCheck = true;
  installCheckPhase = ''
    runHook preInstallCheck
    test "$("$out/bin/alerter" --version)" = ${lib.escapeShellArg finalAttrs.version}
    runHook postInstallCheck
  '';

  passthru = {
    swiftpmVendor = finalAttrs.swiftpmDeps.vendorStaging;
    updateScript = writeShellScript "update-alerter" ''
      exec ${lib.getExe nix-update} --flake --use-github-releases --custom-dep swiftpmVendor alerter
    '';
  };

  meta = {
    description = "Send macOS notifications from the command line and wait for a response";
    homepage = "https://github.com/vjeantet/alerter";
    changelog = "https://github.com/vjeantet/alerter/releases/tag/v${finalAttrs.version}";
    license = lib.licenses.mit;
    mainProgram = "alerter";
    platforms = lib.platforms.darwin;
  };
})
