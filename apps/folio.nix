{
  cmake,
  fetchFromGitHub,
  ffmpegthumbnailer,
  fontconfig,
  glib,
  hicolor-icon-theme,
  lib,
  ninja,
  pkg-config,
  qt6,
  stdenv,
  wayland,
  xdg-desktop-portal,
  xdg-terminal-exec,
  xdg-utils,
  zlib,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "folio";
  version = "0.8.4";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "folio";
    rev = "v${finalAttrs.version}";
    hash = "sha256-pG7OwpeRyCZ5bBmeUPd8AUHDD3Ldoq5/eTX8PJFrDoY=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    fontconfig
    glib
    hicolor-icon-theme
    qt6.qtbase
    qt6.qtdeclarative
    # Optional at build time; present so the media preview viewers work.
    qt6.qtmultimedia
    wayland
    xdg-desktop-portal
    xdg-utils
    zlib
  ];

  # Only the app is built, without Qt Test and the test executables.
  cmakeFlags = [ "-DBUILD_TESTING=OFF" ];

  # Upstream's CMake install rules put Folio where a package does: the
  # binary, its desktop entries, the xdg-desktop-portal chooser backend and
  # D-Bus services, the icon, the bundled plugins, the license and the docs.
  qtWrapperArgs = [
    "--prefix"
    "PATH"
    ":"
    (lib.makeBinPath [
      ffmpegthumbnailer
      glib
      xdg-desktop-portal
      xdg-terminal-exec
      xdg-utils
    ])
    "--set-default"
    "OMARCHY_PATH"
    "/etc/omarchy"
  ];

  meta = {
    description = "Files: Omarchy's keyboard-first, theme-following file manager";
    homepage = "https://github.com/omacom/folio";
    license = lib.licenses.mit;
    mainProgram = "folio";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
