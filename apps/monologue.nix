{
  cmake,
  fetchFromGitHub,
  ffmpeg,
  lib,
  libjpeg_turbo,
  libpulseaudio,
  ninja,
  pkg-config,
  qt6,
  stdenv,
  xdg-desktop-portal,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "monologue";
  version = "0.4.1";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "monologue";
    tag = "v${finalAttrs.version}";
    hash = "sha256-YksthuX2lXMYiYofvrlPElbiBB5p7g4eEEby8q13WLo=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    ffmpeg
    libjpeg_turbo
    libpulseaudio
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtmultimedia
    xdg-desktop-portal
  ];

  # Only the app itself is built; the tests stay in the build dir.
  cmakeBuildTarget = "monologue";

  # Upstream ships no CMake install rules for monologue, so install the pieces
  # its PKGBUILD would: the binary, its desktop entry, icon, and license. The
  # cmake hook leaves the build dir as the working directory here.
  installPhase = ''
    runHook preInstall

    install -Dm755 monologue "$out/bin/monologue"
    install -Dm644 "$src/LICENSE" "$out/share/licenses/monologue/LICENSE"
    install -Dm644 "$src/pkgbuild/monologue.desktop" \
      "$out/share/applications/monologue.desktop"
    install -Dm644 "$src/pkgbuild/monologue.svg" \
      "$out/share/icons/hicolor/scalable/apps/monologue.svg"

    runHook postInstall
  '';

  # Recording, trimming and probing media shell out to ffmpeg/ffprobe; the
  # picker talks to a running xdg-desktop-portal over D-Bus.
  qtWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [
      ffmpeg
      xdg-desktop-portal
    ])
  ];

  meta = {
    description = "A simple, theme-synced webcam recorder for Omarchy";
    homepage = "https://github.com/omacom/monologue";
    license = lib.licenses.mit;
    mainProgram = "monologue";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
