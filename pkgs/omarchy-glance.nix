{
  buildOmarchyPlugin,
  coreutils,
  fetchFromGitHub,
  python3,
  util-linux,
}:

buildOmarchyPlugin {
  pname = "omarchy-glance";
  version = "0.2.0";

  src = fetchFromGitHub {
    owner = "ayandexyz";
    repo = "omarchy-glance";
    tag = "v0.2.0";
    hash = "sha256-gfWM7anFsZVAVQ/MnRynwDknxYplbE3rS+SVgwqhd+U=";
  };

  # The plugin resolves every tool by absolute path for Arch's /usr/bin, which
  # NixOS does not have. Bare names resolve through the session PATH here;
  # glancectl itself comes from ayandexyz/glance-linux, or the plugin's own
  # `glancectlPath` option.
  postPatch = ''
    substituteInPlace GlanceLogic.js \
      --replace-fail 'var DEFAULT_GLANCECTL = "/usr/bin/glancectl"' 'var DEFAULT_GLANCECTL = "glancectl"' \
      --replace-fail 'var SYSTEMCTL = "/usr/bin/systemctl"' 'var SYSTEMCTL = "systemctl"' \
      --replace-fail 'var SETSID = "/usr/bin/setsid"' 'var SETSID = "setsid"' \
      --replace-fail 'var LAUNCH_TERMINAL = "/usr/bin/omarchy-launch-terminal"' 'var LAUNCH_TERMINAL = "omarchy-launch-terminal"' \
      --replace-fail 'var STAT = "/usr/bin/stat"' 'var STAT = "stat"' \
      --replace-fail 'var TIMEOUT = "/usr/bin/timeout"' 'var TIMEOUT = "timeout"' \
      --replace-fail 'var PYTHON3 = "/usr/bin/python3"' 'var PYTHON3 = "python3"' \
      --replace-fail 'var SAFE_PATH = "/usr/bin:/usr/share/omarchy/bin"' 'var SAFE_PATH = "/run/current-system/sw/bin"'
  '';

  runtimeInputs = [
    coreutils
    python3
    util-linux
  ];
}
