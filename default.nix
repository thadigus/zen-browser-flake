{ 
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  copyDesktopItems,
  makeDesktopItem,
  wrapGAppsHook3,
  patchelfUnstable,
  alsa-lib,
  ffmpeg_7,
  curl,
  libva,
  pciutils,
  libGL,
  pipewire
}: 

let
  sources = builtins.fromJSON (builtins.readFile ./sources.json);

  arch = if stdenv.hostPlatform.system == "x86_64-linux" then "x86_64"
    else if stdenv.hostPlatform.system == "aarch64-linux" then "aarch64"
    else throw "zen-browser - unsupport system: ${stdenv.hostPlatform.system}"; 

in
  stdenv.mkDerivation {
    src = fetchurl {
      url = "https://github.com/zen-browser/desktop/releases/download/${ sources.version }/zen.linux-${ arch }.tar.xz";
      hash = sources.hashes.${ arch };
    };

    # stdenv stuff
    sourceRoot = "zen";
    pname = "zen-browser";
    version = sources.version;
    nativeBuildInputs = [
      autoPatchelfHook
      patchelfUnstable
      wrapGAppsHook3
      copyDesktopItems
    ];
    buildInputs = [
      alsa-lib
    ];
    installPhase = ''
      runHook preInstall

      mkdir -p $out/lib/zen
      cp -r . $out/lib/zen

      mkdir -p $out/bin
      ln -s $out/lib/zen/zen $out/bin/zen

      for size in 16 32 48 64 128; do
        install -Dm644 browser/chrome/icons/default/default$size.png \
          $out/share/icons/hicolor/''${size}x''${size}/apps/zen.png
      done

      runHook postInstall
    '';
    preFixup = ''
      gappsWrapperArgs+=(
        --prefix LD_LIBRARY_PATH : "${lib.makeLibraryPath [ ffmpeg_7 ]}"
      )
    '';
    meta = {
      description = "Zen is a firefox-based browser with the aim of pushing your productivity to a new level!";
      homepage = "https://zen-browser.app";
      downloadPage = "https://zen-browser.app/download/";
      changelog = "https://github.com/zen-browser/desktop/releases";
      license = lib.licenses.mpl20;
      sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
      platforms = [ "x86_64-linux" "aarch64-linux" ];
      mainProgram = "zen";
    };
    
    # autoPatchelfHook stuff
    runtimeDependencies = [
      curl
      libva.out
      pciutils
      libGL
    ];
    appendRunpaths = [
      "${libGL}/lib"
      "${pipewire}/lib"
    ];
    patchelfFlags = [ "--no-clobber-old-sections" ];

    # copy DesktopItems stuff
    desktopItems = [
      (makeDesktopItem {
        name = "zen";
        desktopName = "Zen Browser";
        exec = "zen %u";
        icon = "zen";
        startupWMClass = "zen";
        categories = [ "Network" "WebBrowser" ];
        mimeTypes = [
          "text/html"
          "x-scheme-handler/http"
          "x-scheme-handler/https"
        ];
      })
    ];
  }
