{
  cmake,
  fetchFromGitHub,
  lib,
  ninja,
  noto-fonts,
  nss,
  pkg-config,
  qpdf,
  qt6,
  qt6Packages,
  stdenv,
  xdg-desktop-portal,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "signed";
  version = "0.3.2";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "signed";
    tag = "v${finalAttrs.version}";
    hash = "sha256-gTaHcPbmHrXbg8qWuWrSgprEyy34imRrQUFPK4uBh0A=";
  };

  nativeBuildInputs = [
    cmake
    ninja
    pkg-config
    qt6.wrapQtAppsHook
  ];

  buildInputs = [
    noto-fonts
    nss
    qpdf
    qt6.qtbase
    qt6.qtdeclarative
    qt6.qtwayland
    qt6Packages.poppler
    xdg-desktop-portal
  ];

  # Only the app itself is built; the tests stay in the build dir.
  cmakeBuildTarget = "signed";

  # Upstream ships no CMake install rules for signed, so install the pieces its
  # PKGBUILD would: the binary, its desktop entry, icon, and license. The
  # cmake hook leaves the build dir as the working directory here.
  installPhase = ''
    runHook preInstall

    install -Dm755 signed "$out/bin/signed"
    install -Dm644 "$src/LICENSE" "$out/share/licenses/signed/LICENSE"
    install -Dm644 "$src/pkgbuild/signed.desktop" \
      "$out/share/applications/signed.desktop"
    install -Dm644 "$src/pkgbuild/signed.svg" \
      "$out/share/icons/hicolor/scalable/apps/signed.svg"

    runHook postInstall
  '';

  meta = {
    description = "Sign PDFs and fill them in with text and dates";
    homepage = "https://github.com/omacom/signed";
    license = lib.licenses.mit;
    mainProgram = "signed";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
