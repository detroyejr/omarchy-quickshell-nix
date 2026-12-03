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
  pname = "plain";
  version = "0.4.2";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "plain";
    rev = "v${finalAttrs.version}";
    hash = "sha256-q6CgaS0pO2Hx7jcET9+cePSpaemlzD8c89wQekZfqno=";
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
  ];

  # The release version normally comes from the source directory's name, which
  # a Nix fetch does not carry, so set it directly.
  postPatch = ''
    substituteInPlace CMakeLists.txt \
      --replace-fail 'if(source_dir_name MATCHES "^plain-([0-9][0-9.]*)$")' 'if(TRUE)' \
      --replace-fail 'set(PLAIN_VERSION "''${CMAKE_MATCH_1}")' 'set(PLAIN_VERSION "${finalAttrs.version}")'
  '';

  # Upstream ships no CMake install rules for plain, so install the pieces its
  # PKGBUILD would: the binary, its desktop entry, icon, and license. The cmake
  # hook leaves the build dir as the working directory here.
  installPhase = ''
    runHook preInstall

    install -Dm755 plain "$out/bin/plain"
    install -Dm644 "$src/pkgbuild/plain.desktop" \
      "$out/share/applications/plain.desktop"
    install -Dm644 "$src/pkgbuild/plain.svg" \
      "$out/share/icons/hicolor/scalable/apps/plain.svg"
    install -Dm644 "$src/LICENSE" "$out/share/licenses/plain/LICENSE"
    install -Dm644 "$src/README.md" "$out/share/doc/plain/README.md"

    runHook postInstall
  '';

  qtWrapperArgs = [
    "--set-default"
    "OMARCHY_PATH"
    "/etc/omarchy"
  ];

  meta = {
    description = "Plain: Omarchy's keyboard-first editor for config and text files";
    homepage = "https://github.com/omacom/plain";
    license = lib.licenses.mit;
    mainProgram = "plain";
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
})
