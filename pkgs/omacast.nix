{
  buildOmarchyPlugin,
  fetchFromGitHub,
  python3,
}:

buildOmarchyPlugin {
  pname = "omacast";
  version = "0.1.0";

  src = fetchFromGitHub {
    owner = "typecraft-dev";
    repo = "oma-cast";
    rev = "2c388c71e8d40ff6a4f1f9dcfb642ac2215df81a";
    hash = "sha256-ZWOCTVyJDknm7hi+2YdlGG5P6D3PeNZf7StoyHb+ud8=";
  };

  # The superwhisper service helper is a python3 script, whose env shebang
  # patchShebangs rewrites to the store interpreter.
  nativeBuildInputs = [ python3 ];
}
