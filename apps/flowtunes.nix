{
  cmake,
  fetchFromGitHub,
  hicolor-icon-theme,
  lib,
  ninja,
  qt6,
  stdenv,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "flowtunes";
  version = "0.4.1";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "flowtunes";
    rev = "v${finalAttrs.version}";
    hash = "sha256-x9Hv7vNwqJFEcdngw72Snf2qmYp34nyi7HDvhCB7VPs=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    hicolor-icon-theme
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtshadertools
  ];

  # Only the app itself is installed; the tests stay in the build dir.
  cmakeBuildTarget = "flowtunes";

  postInstall = ''
    install -Dm644 "$src/README.md" "$out/share/doc/flowtunes/README.md"
  '';

  qtWrapperArgs = [
    "--set-default"
    "OMARCHY_PATH"
    "/etc/omarchy"
  ];

  meta = {
    description = "Flowtunes: endless music in the genre you pick from Omarchy's local music model";
    homepage = "https://github.com/omacom/flowtunes";
    license = lib.licenses.mit;
    mainProgram = "flowtunes";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
