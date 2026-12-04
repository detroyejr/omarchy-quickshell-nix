{
  buildOmarchyPlugin,
  fetchFromGitHub,
  hyprland,
  perl,
}:

buildOmarchyPlugin {
  pname = "station";
  version = "4.5.4";

  src = fetchFromGitHub {
    owner = "Yakumy";
    repo = "Station";
    tag = "v4.5.4";
    hash = "sha256-0lHbspzo7pq/RYNC4GdM5jjI+5F4HoBAeYIwjK4CN4g=";
  };

  # The wallpaper helpers are perl scripts, whose shebangs patchShebangs
  # rewrites; hyprctl drives the display and workspace calls.
  nativeBuildInputs = [ perl ];

  runtimeInputs = [
    hyprland
    perl
  ];
}
