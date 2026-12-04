{
  buildOmarchyPlugin,
  cmake,
  fetchFromGitHub,
  lib,
  libpulseaudio,
  ninja,
  openssl,
  pkg-config,
  qt6,
  stdenv,
}:

let
  version = "1.3.6";
  src = fetchFromGitHub {
    owner = "thisisgm";
    repo = "omarchy-pods";
    tag = "v${version}";
    hash = "sha256-CMPeGfsLQQSYL1zsBAXChUHkSVTAoSvRlmHhpQoaK0A=";
  };

  # The librepods daemon the bar widget talks to over its IPC socket. Upstream's
  # `setup` builds it on the user's machine (pacman, then a user-local cmake
  # install and systemd unit); the Nix package ships it built instead.
  daemon = stdenv.mkDerivation {
    pname = "librepods";
    inherit version src;

    sourceRoot = "${src.name}/daemon";

    nativeBuildInputs = [
      cmake
      ninja
      pkg-config
      qt6.wrapQtAppsHook
    ];

    buildInputs = [
      libpulseaudio
      openssl
      qt6.qtbase
      qt6.qtconnectivity
      qt6.qtdeclarative
      qt6.qttools
    ];

    # The tests drive real Bluetooth hardware a sandbox does not have.
    cmakeFlags = [ (lib.cmakeBool "BUILD_TESTING" false) ];

    meta = {
      description = "AirPods battery and control daemon";
      license = lib.licenses.mit;
      mainProgram = "librepods";
      platforms = lib.platforms.linux;
    };
  };
in
buildOmarchyPlugin {
  pname = "omarchy-pods";
  version = "1.3.6";
  inherit src;

  runtimeInputs = [ daemon ];

  postPatch = ''
        # Point the shipped unit at the store daemon, and make `setup` register it
        # instead of running Arch's pacman and a user-local cmake build.
        substituteInPlace daemon/librepods.service \
          --replace-fail 'ExecStart=%h/.local/bin/librepods --headless' 'ExecStart=${daemon}/bin/librepods --headless'
        cat > setup <<'EOF'
    #!/bin/bash
    # omarchy plugin add only clones files, so this is the rest of the install.
    # The Nix package ships the librepods daemon built, with its unit already
    # pointing at the store, so this just registers the user service.
    set -euo pipefail

    systemctl --user daemon-reload
    systemctl --user enable librepods.service
    systemctl --user restart librepods.service

    echo "librepods is running."
    echo "The bar icon stays hidden until AirPods are connected."
    echo "Keep it visible: omarchy bar set io.github.thisisgm.omapods hideWhenDisconnected false --json"
    EOF
  '';
}
