{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeDesktopItem,
  copyDesktopItems,
  libxcb,
  libxkbcommon,
  libglvnd,
  vulkan-loader,
  wayland,
}:
let
  release = lib.importJSON ./release.json;
in
stdenv.mkDerivation {
  pname = "ducklocal";
  inherit (release) version;

  src = fetchurl {
    url = "https://github.com/JetSquirrel/DuckLocal/releases/download/v${release.version}/ducklocal-linux-x86_64.tar.gz";
    inherit (release) hash;
  };

  nativeBuildInputs = [
    autoPatchelfHook
    copyDesktopItems
  ];
  buildInputs = [
    stdenv.cc.cc.lib
    libxcb
    libxkbcommon
  ];
  # wgpu and GPUI dlopen Vulkan, EGL and the Wayland client at runtime; patchelf --print-needed does not list them.
  appendRunpaths = [
    (lib.makeLibraryPath [
      libglvnd
      vulkan-loader
      wayland
    ])
    "/run/opengl-driver/lib"
  ];

  dontConfigure = true;
  dontBuild = true;

  installPhase = ''
    runHook preInstall
    install -Dm755 ducklocal $out/bin/ducklocal
    install -Dm644 ${../assets/logo-cropped.png} $out/share/pixmaps/ducklocal.png
    runHook postInstall
  '';

  desktopItems = [
    (makeDesktopItem {
      name = "ducklocal";
      desktopName = "DuckLocal";
      comment = "Local-first workspace for querying data with DuckDB";
      exec = "ducklocal %F";
      icon = "ducklocal";
      categories = [
        "Development"
        "Database"
      ];
    })
  ];

  # A missing library passes autoPatchelf only when nothing names it; running the binary does not.
  doInstallCheck = true;
  installCheckPhase = ''
    $out/bin/ducklocal --version | grep -F ${release.version}
  '';

  meta = {
    description = "Local-first workspace for querying and exploring data, built on DuckDB";
    homepage = "https://github.com/JetSquirrel/DuckLocal";
    changelog = "https://github.com/JetSquirrel/DuckLocal/releases/tag/v${release.version}";
    license = lib.licenses.asl20;
    mainProgram = "ducklocal";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
