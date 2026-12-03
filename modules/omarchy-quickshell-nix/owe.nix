{
  lib,
  stdenv,
  meson,
  ninja,
  pkg-config,
  makeWrapper,
  fetchFromGitHub,
  wayland,
  wayland-scanner,
  wayland-protocols,
  libGL,
  libepoxy,
  mpv,
  ffmpeg,
  systemd,
  socat,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "owe";
  version = "0.2.20";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "owe";
    rev = "v${finalAttrs.version}";
    hash = "sha256-VtjXZT/aeUrluLREOXaeoYh7JcxOD/YTpiBSSZq7EXk=";
  };

  # The suite's tests drive the renderer against a live compositor and a GL
  # context, which a Nix build sandbox does not have.
  doCheck = false;

  nativeBuildInputs = [
    meson
    ninja
    pkg-config
    makeWrapper
    wayland-scanner
  ];

  buildInputs = [
    wayland
    wayland-protocols
    libGL
    libepoxy
    mpv
    ffmpeg
    systemd
  ];

  mesonBuildType = "release";

  # The hypridle helper and the theme-set hook ping the daemon's socket
  # through socat; the compiled tools speak IPC themselves.
  postInstall = ''
    install -Dm755 "$src/hooks/owe-idle" "$out/bin/owe-idle"
    install -Dm755 "$src/hooks/theme-set.d/10-owe-sync" "$out/share/owe/10-owe-sync"
    wrapProgram "$out/bin/owe-idle" --prefix PATH : ${lib.makeBinPath [ socat ]}
    wrapProgram "$out/share/owe/10-owe-sync" --prefix PATH : ${lib.makeBinPath [ socat ]}
  '';

  meta = {
    description = "High-performance wallpaper engine for Omarchy that plays video, GIF and stills as the Hyprland background";
    homepage = "https://github.com/omacom/owe";
    license = lib.licenses.mit;
    mainProgram = "owe";
    platforms = lib.platforms.linux;
  };
})
