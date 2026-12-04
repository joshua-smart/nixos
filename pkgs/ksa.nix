{
  lib,
  stdenvNoCC,
  fetchurl,
  callPackage,
  makeBinaryWrapper,
  autoPatchelfHook,
  gcc,
  libgcc,
  icu,
  libx11,
  libxcursor,
  libxinerama,
  libxi,
  libxrandr,
  libGL,
  libglvnd,
  libxkbcommon,
  wayland,
  alsa-lib,
  vulkan-loader,
  vulkan-validation-layers,
  libpulseaudio,
  dotnet-runtime_10,
  makeDesktopItem,
}:
stdenvNoCC.mkDerivation (finalAttrs: rec {
  version = "2026.7.9.5018"; # Bump to update
  pname = "ksa";
  src = fetchurl {
    name = "setup_ksa_v${version}.tar.gz";
    url = "https://ksa-linux.aa5e8942dc923bc6bb7f40be4f2e4a41.r2.cloudflarestorage.com/setup_ksa_v2026.7.9.5018.tar.gz?X-Amz-Expires=86400&X-Amz-Algorithm=AWS4-HMAC-SHA256&X-Amz-Credential=c8413af1083b474af8ba9d91e4defe93%2F20260725%2Fus-east-1%2Fs3%2Faws4_request&X-Amz-Date=20260725T120623Z&X-Amz-SignedHeaders=host&X-Amz-Signature=5397eca006ba83d87b6a4e42dcf31025ec0007748cad7443ba1117cb36650cc2";
    sha256 = "sha256-9OL05WYi01ZD4aCW2G9B4U4L88NubnOWpo2tZ+NgxWE=";
  };

  dontBuild = true;
  dontConfigure = true;

  nativeBuildInputs = [
    autoPatchelfHook
    makeBinaryWrapper
  ];

  buildInputs = [
    libgcc
    icu
    wayland
    libx11
    libxcursor
    libxinerama
    libxi
    libxrandr
    libGL
    libglvnd
    libxkbcommon
    alsa-lib
    vulkan-loader
    vulkan-validation-layers
    libpulseaudio
    dotnet-runtime_10
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p $out/bin $out/share/ksa
    cp -a * $out/share/ksa
    chmod +x $out/share/ksa/KSA
    chmod +x $out/share/ksa/Brutal.Monitor.Subprocess

    makeBinaryWrapper "$out/share/ksa/KSA" "$out/bin/KSA" \
      --unset WAYLAND_DISPLAY \
      --unset WAYLAND_SOCKET \
      --set XDG_SESSION_TYPE "x11" \
      --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath finalAttrs.buildInputs}" \
      --prefix VK_LAYER_PATH : "${vulkan-validation-layers}/share/vulkan/explicit_layer.d" \
      --prefix PATH : "${dotnet-runtime_10}" \
      --set DOTNET_ROOT "${dotnet-runtime_10}/share/dotnet" \
      --set DOTNET_ROOT_X64 "${dotnet-runtime_10}/share/dotnet" \
      --chdir $out/share/ksa

    install -Dm755 -t $out/share/applications ${
      makeDesktopItem {
        name = "KSA";
        desktopName = "KSA";
        exec = "KSA";
      }
    }/share/applications/KSA.desktop

    runHook postInstall
  '';

  strictDeps = true;
  __structuredAttrs = true;

  meta = {
    homepage = "https://ksa.ahwoo.com";
    description = "Mission to create the spaceflight game that inspires the next generation of space explorers";
    #changelog = ""; # Space intentionally left blank, at the moment of writing, changelogs are only published in the game's discord
    license = lib.licenses.unfree;
    platforms = [ "x86_64-linux" ];
    mainProgram = "KSA";
    maintainers = with lib.maintainers; [
      leha44581
      maevii
    ];
  };
})
