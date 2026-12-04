{
  buildOmarchyPlugin,
  coreutils,
  curl,
  fetchFromGitHub,
  gh,
  git,
  jq,
  perl,
  qrencode,
  quickshell,
  util-linux,
  xdg-utils,
}:

buildOmarchyPlugin {
  pname = "omalauncher";
  version = "1.3.10";

  src = fetchFromGitHub {
    owner = "SimonSchubert";
    repo = "omalauncher-omarchy-plugin";
    rev = "c18a318f9525520ec33732ac59bb9d9a8d5d16d3";
    hash = "sha256-Irrb1BNfDk1OST3zuqGSwgFxFUBxgwG9GgsnBlU1SEY=";
  };

  # The `omarchy-widgets` CLI manages the widget store over curl+jq, shares
  # widgets through perl, prints QR codes, and runs the app and agents via
  # quickshell's ipc. pacman stays an Arch-only path: the script lists a
  # widget's required packages when pacman is missing.
  runtimeInputs = [
    coreutils
    curl
    gh
    git
    jq
    perl
    qrencode
    quickshell
    util-linux
    xdg-utils
  ];
}
