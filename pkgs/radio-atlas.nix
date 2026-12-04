{
  bash,
  buildOmarchyPlugin,
  bubblewrap,
  coreutils,
  curl,
  fetchFromGitHub,
  glibc,
  iproute2,
  jq,
  mpv,
  pulseaudio,
  python3,
  socat,
  util-linux,
}:

buildOmarchyPlugin {
  pname = "radio-atlas";
  version = "0.2.0";

  src = fetchFromGitHub {
    owner = "AksharP5";
    repo = "omarchy-radio-atlas";
    tag = "v0.2.0";
    hash = "sha256-wAdo0FPfN8AaK3T7/gFzpCVimCpxxWiv9FwZAO8RiS0=";
  };

  # Playback runs an mpv socket under a bwrap network sandbox, with an MPRIS
  # bridge, a URL proxy and a state store, all as the plugin's own scripts.
  # getent comes from glibc's bin output.
  runtimeInputs = [
    bash
    bubblewrap
    coreutils
    curl
    glibc
    iproute2
    jq
    mpv
    pulseaudio
    python3
    socat
    util-linux
  ];

  # The scripts were written for Arch, where everything sits in /usr/bin,
  # which NixOS does not have; bare names resolve through the wrapped
  # scripts' PATH here.
  postPatch = ''
    substituteInPlace radio-session \
      --replace-fail '/usr/bin/python3' 'python3' \
      --replace-fail '/usr/bin/bash' 'bash'
    substituteInPlace radio-proxy \
      --replace-fail '"/usr/bin/ip"' '"ip"'
  '';
}
