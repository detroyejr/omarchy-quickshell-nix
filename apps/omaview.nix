{
  cmake,
  fetchFromGitHub,
  hicolor-icon-theme,
  lib,
  ninja,
  pkg-config,
  qt6,
  stdenv,
  wayland,
  wayland-protocols,
  wayland-scanner,
  wireplumber,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "omaview";
  version = "0.1.2";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omaview";
    rev = "v${finalAttrs.version}";
    hash = "sha256-+ZuJPfMCNDM2UT1+fXPCu9IAw3pn0HLzTJVa5MQ2SNs=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    qt6.wrapQtAppsHook
    wayland-scanner
  ];

  buildInputs = [
    hicolor-icon-theme
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtmultimedia
    qt6.qtwayland
    wayland
    wayland-protocols
  ];

  # Only the app itself is installed; the tests stay in the build dir.
  cmakeBuildTarget = "omaview";

  postInstall = ''
    install -Dm644 "$src/README.md" "$out/share/doc/omaview/README.md"
  '';

  qtWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [ wireplumber ])
    "--set-default"
    "OMARCHY_PATH"
    "/etc/omarchy"
  ];

  meta = {
    description = "Omaview: Omarchy's picture viewer and media player";
    homepage = "https://github.com/omacom/omaview";
    license = lib.licenses.mit;
    mainProgram = "omaview";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
