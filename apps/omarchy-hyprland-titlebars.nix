{
  lib,
  fetchFromGitHub,
  cmake,
  pkg-config,
  hyprgraphics,
  hyprland,
  libdrm,
  libinput,
  udev,
  pixman,
  wayland,
  libxkbcommon,
}:

let
  version = "0.7.4";
in
hyprland.stdenv.mkDerivation {
  pname = "omarchy-hyprland-titlebars";
  inherit version;

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omarchy-hyprland-titlebars";
    tag = "v${version}";
    hash = "sha256-dDeuwS5SNIgst/1QZt0ODJAHJYfAWHsWmgdLawtKix4=";
  };

  nativeBuildInputs = [
    cmake
    pkg-config
  ];

  buildInputs = [
    hyprgraphics
    hyprland
  ]
  ++ hyprland.buildInputs
  ++ [
    libdrm
    libinput
    udev
    pixman
    wayland
    libxkbcommon
  ];

  meta = {
    description = "Titlebars for Omarchy's floating workspaces";
    homepage = "https://github.com/omacom/omarchy-hyprland-titlebars";
    license = with lib.licenses; [
      bsd3
      mit
    ];
    platforms = [
      "x86_64-linux"
      "aarch64-linux"
    ];
  };
}
