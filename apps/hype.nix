{
  cmake,
  fetchFromGitHub,
  ffmpeg,
  lib,
  libwebp,
  ninja,
  pkg-config,
  qt6,
  stdenv,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "hype";
  version = "0.7.1";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "hype";
    tag = "v${finalAttrs.version}";
    hash = "sha256-LeON8trdFa2xlLkSnBDXkuXs2pL9wKzh/FQFay47+Rw=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    ffmpeg
    libwebp
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtimageformats
    qt6.qtmultimedia
    qt6.qtsvg
    zlib
  ];

  # The release version normally comes from the source directory's name, which
  # a Nix fetch does not carry, so set it directly.
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'if(source_dir_name MATCHES "^hype-([0-9][0-9.]*)$")' 'if(TRUE)' \
      --replace-fail 'set(HYPE_VERSION "''${CMAKE_MATCH_1}")' 'set(HYPE_VERSION "${finalAttrs.version}")'
  '';

  # Only the app itself is built; the tests need Qt Pdf, from qt6-webengine.
  cmakeBuildTarget = "hype";

  # Upstream ships no CMake install rules for hype, so install the pieces its
  # PKGBUILD would: the binary, its desktop entry, icon, and license. The
  # cmake hook leaves the build dir as the working directory here.
  installPhase = ''
    runHook preInstall

    install -Dm755 hype "$out/bin/hype"
    install -Dm644 "$src/pkgbuild/hype.desktop" "$out/share/applications/hype.desktop"
    install -Dm644 "$src/pkgbuild/hype.svg" "$out/share/icons/hicolor/scalable/apps/hype.svg"
    install -Dm644 "$src/LICENSE" "$out/share/licenses/hype/LICENSE"

    runHook postInstall
  '';

  # Video export shells out to ffmpeg and probes media with ffprobe.
  qtWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ ffmpeg ])
  ];

  meta = {
    description = "Simple Markdown presentations with a visual slide editor";
    homepage = "https://github.com/omacom/hype";
    license = lib.licenses.mit;
    mainProgram = "hype";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
