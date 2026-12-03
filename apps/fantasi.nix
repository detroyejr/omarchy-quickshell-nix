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
  pname = "fantasi";
  version = "0.3.4";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "fantasi";
    rev = "v${finalAttrs.version}";
    hash = "sha256-iF5Or+Ug8D0sEVa8H39ebgMyuMN5J8t6Apnhw0A1Gnk=";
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
  cmakeBuildTarget = "fantasi";

  postInstall = ''
    install -Dm644 "$src/README.md" "$out/share/doc/fantasi/README.md"
  '';

  qtWrapperArgs = [
    "--set-default"
    "OMARCHY_PATH"
    "/etc/omarchy"
  ];

  meta = {
    description = "Fantasi: make images, video clips and songs with Omarchy's local models";
    homepage = "https://github.com/omacom/fantasi";
    license = lib.licenses.mit;
    mainProgram = "fantasi";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
