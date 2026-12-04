{
  lib,
  stdenvNoCC,
  fetchurl,
  unzip,
}:
let
  version = "18.35363.0";
  rev = "a0139420853e30026650186c4e4b89bcad9e6f90";
in
stdenvNoCC.mkDerivation {
  pname = "claude-desktop";
  inherit version;

  src = fetchurl {
    url = "https://downloads.claude.ai/releases/darwin/universal/${version}/Claude-${rev}.zip";
    hash = "sha256-guAPOrOz2idvTuC5NHsqYNa+j7jbzfLtJqbTp7gVHgg=";
  };

  nativeBuildInputs = [ unzip ];
  sourceRoot = ".";

  installPhase = ''
    runHook preInstall
    mkdir -p $out/Applications
    cp -R Claude.app $out/Applications/
    runHook postInstall
  '';

  # Patching or stripping would invalidate the app's code signature.
  dontFixup = true;

  meta = {
    description = "Anthropic's official Claude desktop app";
    homepage = "https://claude.com/download";
    license = lib.licenses.unfree;
    platforms = [ "aarch64-darwin" "x86_64-darwin" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
