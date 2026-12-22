{
  lib,
  stdenv,
  fetchFromGitHub,
  makeWrapper,
  coreutils,
  quickshell,
  xdg-terminal-exec,
  imagemagick,
  gum,
  python3,
  gtk3,
  iw,
  procps,
  socat,
  jq,
  lua,
  flock,
  chromium,
  curl,
  ffmpeg,
  ffmpegthumbnailer,
  gpu-screen-recorder,
  libxkbcommon,
  power-profiles-daemon,
  slurp,
  gsettings-desktop-schemas,
  glib,
  xdg-utils,
  nodejs,
  ttfx,
  uwsm,
  vips,
  wl-clipboard,
  writeText,
  screensaverPackage,
  omasnap,
  folio,
  plain,
  titlebarsPackage,
  enableMenu ? false,
  enableBackground ? false,
  themeAssets ? { },
  extraPlugins ? [ ],
  shellConfig ? "",
  launcherHiddenEntries ? [ ],
}:

let
  version = "4.6.2";

  src = fetchFromGitHub {
    owner = "omacom";
    repo = "omarchy";
    rev = "ce72105dcd52e2708d291c824a55683700d11928";
    hash = "sha256-ewVuRYIYBb/aR97RStdu0pI/raPIOjfb2dGkYy0OWhU=";
  };

  shellConfigFile = writeText "shell.json" "${shellConfig}\n";
  launcherHiddenEntriesFile = writeText "launcher.hides" (
    lib.concatStringsSep "\n" launcherHiddenEntries + "\n"
  );
  webAppsInstallPhase = import ./webapps.nix { inherit lib; };

in
stdenv.mkDerivation (attrs: {
  pname = "omarchy-quickshell";
  inherit src version;

  buildInputs = [ imagemagick ];
  nativeBuildInputs = [
    makeWrapper
    python3
  ];

  runtimeInputs = [
    coreutils
    chromium
    curl
    ffmpeg
    ffmpegthumbnailer
    flock
    glib
    gpu-screen-recorder
    gsettings-desktop-schemas
    gtk3
    gum
    imagemagick
    iw
    jq
    libxkbcommon
    lua
    nodejs
    omasnap
    folio
    plain
    power-profiles-daemon
    procps
    screensaverPackage
    slurp
    socat
    ttfx
    uwsm
    vips
    wl-clipboard
    xdg-terminal-exec
    xdg-utils
  ];

  installPhase = ''
        runHook preInstall

    mkdir -p "$out/share/omarchy" "$out/bin" "$out/share/applications" "$out/share/icons/hicolor/256x256/apps" $out/share/fonts/truetype \
          && cp -r applications bin shell config default icons themes icon.png icon.txt logo.svg logo.txt "$out/share/omarchy/" \
          && cp -r $out/share/omarchy/default/fonts/omarchy $out/share/fonts/truetype

        ${lib.optionalString (themeAssets ? backgrounds) ''
          # Include upstream stills when staging each theme.
          for dir in ${themeAssets.backgrounds}/*/; do
            theme="''${dir%/}"
            theme="''${theme##*/}"
            [[ -d "$out/share/omarchy/themes/$theme" ]] || continue
            install -d "$out/share/omarchy/themes/$theme/backgrounds"
            cp "$dir"* "$out/share/omarchy/themes/$theme/backgrounds/"
          done
        ''}

        ${lib.optionalString (themeAssets ? loops) ''
          # Only themes with published loops are animated.
          for dir in ${themeAssets.loops}/*/; do
            theme="''${dir%/}"
            theme="''${theme##*/}"
            [[ -d "$out/share/omarchy/themes/$theme" ]] || continue
            install -d "$out/share/omarchy/themes/$theme/backgrounds/loops"
            cp "$dir"*.mp4 "$out/share/omarchy/themes/$theme/backgrounds/loops/"
          done
        ''}

        # Dock's Apps grid uses the shared desktop-entry library, but the
        # shell normally exposes that API only to menu plugins. Grant it to
        # the built-in dock service as well.
        substituteInPlace "$out/share/omarchy/shell/shell.qml" \
          --replace-fail \
          'appLibrary: shell.manifestHasKind(manifest, "menu")' \
          'appLibrary: shell.manifestHasKind(manifest, "menu") || key === "omarchy.dock"'

        substituteInPlace "$out/share/omarchy/default/hypr/workspace-modes.lua" \
          --replace-fail \
          '"/usr/lib/omarchy-hyprland-titlebars/titlebars.so"' \
          '"${titlebarsPackage}/lib/omarchy-hyprland-titlebars/titlebars.so"'

        # These scripts source the shared helper, so bypass its executable wrapper.
        substituteInPlace \
          "bin/omarchy-bar" \
          "bin/omarchy-dock" \
          "$out/share/omarchy/bin/omarchy-bar" \
          "$out/share/omarchy/bin/omarchy-dock" \
          --replace-fail \
          "source omarchy-shell-config" \
          'source "$OMARCHY_PATH/bin/omarchy-shell-config"'

        substituteInPlace \
          "bin/omarchy-launch-about" \
          "$out/share/omarchy/bin/omarchy-launch-about" \
          --replace-fail \
          "source omarchy-branding-about-animation" \
          'source "$OMARCHY_PATH/bin/omarchy-branding-about-animation"'

        substituteInPlace \
          "bin/omarchy-pkg-install" \
          "bin/omarchy-pkg-aur-install" \
          "$out/share/omarchy/bin/omarchy-pkg-install" \
          "$out/share/omarchy/bin/omarchy-pkg-aur-install" \
          --replace-fail \
          "source omarchy-sudo-keepalive" \
          'source "$OMARCHY_PATH/bin/omarchy-sudo-keepalive"'

        substituteInPlace \
          "bin/omarchy-sudo-passwordless" \
          "bin/omarchy-update-stay-awake" \
          "$out/share/omarchy/bin/omarchy-sudo-passwordless" \
          "$out/share/omarchy/bin/omarchy-update-stay-awake" \
          --replace-fail \
          'source "''${security_entrypoint%/*}/omarchy-security-functions" || exit 126' \
          'source "$OMARCHY_PATH/bin/omarchy-security-functions" || exit 126'

        # The update scripts source this helper through their own directory,
        # which is the wrapped bin copy rather than the sourceable share one.
        substituteInPlace \
          "bin/omarchy-update" \
          "bin/omarchy-update-keyring" \
          "$out/share/omarchy/bin/omarchy-update" \
          "$out/share/omarchy/bin/omarchy-update-keyring" \
          --replace-fail \
          'source "$(dirname -- "''${BASH_SOURCE[0]}")/omarchy-update-keyring-wkd-sync"' \
          'source "$OMARCHY_PATH/bin/omarchy-update-keyring-wkd-sync"'

        find bin "$out/share/omarchy" -type f -print0 \
          | xargs -0 grep -IlZ -E '(^|[^[:alnum:]_./-])(pgrep|pkill)[[:space:]]' \
          | xargs -0 -r sed -i -E \
            -e 's@(^|[^[:alnum:]_./-])pgrep([[:space:]])@\1${lib.getBin procps}/bin/pgrep\2@g' \
            -e 's@(^|[^[:alnum:]_./-])pkill([[:space:]])@\1${lib.getBin procps}/bin/pkill\2@g'

        # Browser theme scripts source these helpers through OMARCHY_PATH.
        install -d "$out/share/omarchy/install/helpers"
        cp install/helpers/browser-policy.sh install/helpers/as-root.sh \
          "$out/share/omarchy/install/helpers/"

        substituteInPlace "bin/omarchy-theme-set-browser" \
          --replace-fail \
          'source "$OMARCHY_PATH/install/helpers/browser-policy.sh"' \
          "source \"$out/share/omarchy/install/helpers/browser-policy.sh\""

        # These scripts re-exec themselves through sudo or pkexec with
        # $PACKAGED_PATH, which upstream points at /usr/bin. Send them to the
        # package's own bin, where sudo and pkexec can find them.
        substituteInPlace \
          "bin/omarchy-theme-set-splash-colors" \
          "bin/omarchy-dns" \
          "bin/omarchy-system-factory-reset" \
          "bin/omarchy-install-chromium-claude" \
          "bin/omarchy-theme-set-browser-policy" \
          --replace-fail \
          "PACKAGED_PATH=/usr/bin/omarchy-" \
          "PACKAGED_PATH=$out/bin/omarchy-"

        # The same scripts pin PATH to system directories when running as
        # root, which are empty on NixOS. Keep the pin, but lead with the
        # package's bin and the system profile so root still finds every tool.
        substituteInPlace \
          "bin/omarchy-theme-set-splash-colors" \
          "bin/omarchy-dns" \
          "bin/omarchy-locale-generate" \
          "bin/omarchy-network-wifi-powersave" \
          "bin/omarchy-setup-security-fingerprint-enroll" \
          "bin/omarchy-theme-set-browser-policy" \
          --replace-fail \
          'export PATH=/usr/local/sbin:/usr/local/bin:/usr/bin:/usr/sbin:/bin:/sbin' \
          "export PATH=$out/bin:${lib.makeBinPath attrs.runtimeInputs}:/run/current-system/sw/bin:/usr/local/sbin:/usr/local/bin:/usr/bin:/usr/sbin:/bin:/sbin"

        ${lib.optionalString (!enableMenu) ''
          rm -rf "$out/share/omarchy/shell/plugins/menu"
        ''}

        ${lib.optionalString (!enableBackground) ''
          rm -rf "$out/share/omarchy/shell/plugins/background"
        ''}

        # Dropping the omarchy prefix so that we don't sed replace this later.
        substituteInPlace "bin/omarchy-theme-set" \
          --replace-fail \
          'THEME_SET_LOCK="''${XDG_RUNTIME_DIR:-/tmp}/omarchy-theme-set.lock"' \
          'THEME_SET_LOCK="/tmp/theme-set.lock"'

        substituteInPlace "bin/omarchy-dev-font" \
          --replace-fail \
          "#!/usr/bin/python3" \
          "#!${lib.getBin python3}/bin/python3"

        substituteInPlace "bin/omarchy-branding-screensaver" \
          --replace-fail \
          'set -euo pipefail' \
          'set -euo pipefail

    branding_dir="$HOME/.config/omarchy/branding"
    screensaver_asset="$branding_dir/screensaver.txt"

    mkdir -p "$branding_dir"'

        substituteInPlace "bin/omarchy-branding-screensaver" \
          --replace-fail \
          '~/.config/omarchy/branding/screensaver.txt' \
          '"$screensaver_asset"'

        for script in \
          "bin/omarchy-sudo-passwordless" \
          "bin/omarchy-security-functions" \
          "bin/omarchy-update-stay-awake" \
          "$out/share/omarchy/bin/omarchy-sudo-passwordless" \
          "$out/share/omarchy/bin/omarchy-security-functions" \
          "$out/share/omarchy/bin/omarchy-update-stay-awake"; do
          if [[ -f "$script" ]] && grep -qF "/usr/bin/readlink" "$script"; then
            substituteInPlace "$script" \
              --replace-fail \
              "/usr/bin/readlink" \
              "${lib.getBin coreutils}/bin/readlink"
          fi
        done

        substituteInPlace "bin/omarchy-launch-terminal" \
          --replace-fail \
          '-- xdg-terminal-exec --dir="$cwd"' \
          '-- ${lib.getBin xdg-terminal-exec}/bin/xdg-terminal-exec --dir="$cwd"'

        substituteInPlace "bin/omarchy-launch-floating-terminal-with-presentation" \
          --replace-fail \
          '-- xdg-terminal-exec --app-id=org.omarchy.terminal' \
          '-- ${lib.getBin xdg-terminal-exec}/bin/xdg-terminal-exec --app-id=org.omarchy.terminal'

        # nixpkgs' Chromium ships chromium-browser.desktop, not chromium.desktop.
        substituteInPlace "bin/omarchy-launch-webapp" \
          --replace-fail \
          'browsers=(google-chrome.desktop chromium.desktop)' \
          'browsers=(google-chrome.desktop chromium-browser.desktop)'

        substituteInPlace "bin/omarchy-network-speedtest" \
          --replace-fail \
          "/usr/bin/iw" \
          "${lib.getBin iw}/bin/iw"

        substituteInPlace \
          "$out/share/omarchy/shell/services/AppLibrary.qml" \
          --replace-fail \
          "gtk-launch" \
          "${lib.getBin gtk3}/bin/gtk-launch"


        cp "bin/omarchy-default-agent" "$out/share/omarchy/bin/omarchy-default-agent"

        # OpenCode Mini launches through the opencode CLI, and an agent that
        # nixpkgs already provides is left to NixOS instead of the installer.
        substituteInPlace \
          "bin/omarchy-agent" \
          "$out/share/omarchy/bin/omarchy-agent" \
          --replace-fail \
          '  agent=$(omarchy-default-agent)
    fi' \
          '  agent=$(omarchy-default-agent)
    fi

    # OpenCode Mini runs through the opencode CLI.
    agent_command=$agent
    [[ $agent == "opencode-mini" ]] && agent_command=opencode' \
          --replace-fail \
          'omarchy-cmd-missing "$agent" && ! { [[ $agent == "openclaw" ]]' \
          'omarchy-cmd-missing "$agent_command" && ! { [[ $agent == "openclaw" ]]' \
          --replace-fail \
          'if omarchy-install-ai-cli --package "$agent" &>/dev/null; then' \
          'if omarchy-install-ai-cli --package "$agent_command" &>/dev/null; then' \
          --replace-fail \
          'omarchy-install-ai-cli "$agent" || exit 1' \
          'omarchy-install-ai-cli "$agent_command" || exit 1' \
          --replace-fail \
          '"omarchy-install-ai-cli $agent && ''${relaunch% }"' \
          '"omarchy-install-ai-cli $agent_command && ''${relaunch% }"' \
          --replace-fail \
          'opencode)
      resume_supported=true
      command=(opencode --auto)' \
          'opencode-mini)
      resume_supported=true
      command=(opencode mini)
      [[ -n ''${prompt:-} ]] && command+=(--prompt "$prompt")
      ;;
    opencode)
      resume_supported=true
      command=(opencode --auto)'

        substituteInPlace \
          "bin/omarchy-default-agent" \
          "$out/share/omarchy/bin/omarchy-default-agent" \
          --replace-fail \
          '# omarchy:args=[local|pi|omp|opencode|ori|' \
          '# omarchy:args=[local|pi|omp|opencode|opencode-mini|ori|' \
          --replace-fail \
          '<local|pi|omp|opencode|ori|' \
          '<local|pi|omp|opencode|opencode-mini|ori|' \
          --replace-fail \
          'opencode | open-code) agent="opencode"; name="OpenCode" ;;' \
          'opencode | open-code) agent="opencode"; name="OpenCode" ;;
    opencode-mini) agent="opencode-mini"; name="OpenCode Mini" ;;' \
          --replace-fail \
          'esac

    # Hermes and OpenClaw are self-updating runtimes' \
          'esac

    # The CLI behind an agent name: OpenCode Mini runs through the opencode CLI.
    agent_cli=$agent
    [[ $agent == "opencode-mini" ]] && agent_cli=opencode

    # An agent already on PATH from nixpkgs is installed and updated by NixOS, so
    # it wins over the installer: presence checks pass and installs become no-ops.
    nixpkgs_binary() {
      local binary
      binary=$(command -v "$agent_cli" 2>/dev/null) || return 1
      [[ $(readlink -f "$binary" 2>/dev/null) == /nix/store/* ]]
    }

    # Hermes and OpenClaw are self-updating runtimes' \
          --replace-fail \
          'else
      agent_present() { omarchy-install-ai-cli --check "$agent"; }
      agent_install() { omarchy-install-ai-cli "$agent"; }
    fi' \
          'else
      agent_present() { nixpkgs_binary || omarchy-install-ai-cli --check "$agent_cli"; }
      agent_install() { nixpkgs_binary && return; omarchy-install-ai-cli "$agent_cli"; }
    fi' \
          --replace-fail \
          '"omarchy-install-ai-cli $agent && omarchy-default-agent --select $agent"' \
          '"omarchy-install-ai-cli $agent_cli && omarchy-default-agent --select $agent"'

        substituteInPlace "bin/omarchy-menu-keybindings" \
          --replace-fail \
          'local config = os.getenv("HOME") .. "/.config/hypr/hyprland.lua"' \
          'local config_home = os.getenv("XDG_CONFIG_HOME")
    if not config_home or config_home == "" then
      config_home = (os.getenv("HOME") or "") .. "/.config"
    end
    local config = config_home .. "/hypr/hyprland.lua"'

        substituteInPlace "bin/omarchy-menu-tmux-keybindings" \
          --replace-fail \
          'config_file="''${TMUX_CONF:-$HOME/.config/tmux/tmux.conf}"' \
          'config_file="''${TMUX_CONF:-''${XDG_CONFIG_HOME:-$HOME/.config}/tmux/tmux.conf}"'

        find bin \
          -type f \
          -name "omarchy-*" \
          -exec sed -Ei "s,(^| )(omarchy-.*),\\1$out/bin/\\2," "{}" \; \
          && find bin \
          -type f \
          -name "omarchy-*" \
          -exec sed -Ei 's,\~\/.config,''${XDG_CONFIG_HOME-~/.config},' "{}" \; \
          && cp -r bin/* "$out/bin/"

        # The wrapped omarchy-restart-gum uses exec, so it cannot be sourced by
        # the floating-terminal launcher. Source the original helper instead.
        substituteInPlace "$out/bin/omarchy-launch-floating-terminal-with-presentation" \
          --replace-fail \
          "source $out/bin/omarchy-restart-gum" \
          "source $out/share/omarchy/bin/omarchy-restart-gum"

        substituteInPlace "$out/bin/omarchy-launch-shell" \
          --replace-fail "quickshell" "${quickshell}/bin/qs"

        ${lib.optionalString (shellConfig != "") ''
          install -Dm644 ${shellConfigFile} \
            "$out/share/omarchy/config/omarchy/shell.json"
        ''}

        cat ${launcherHiddenEntriesFile} >> "$out/share/omarchy/default/omarchy/launcher.hides"

        ${lib.concatMapStringsSep "\n" (plugin: ''
          install -d "$out/share/omarchy/shell/plugins/${plugin.omarchyPlugin.name}"
          cp -r "${plugin}"/. "$out/share/omarchy/shell/plugins/${plugin.omarchyPlugin.name}"
        '') extraPlugins}

        ${webAppsInstallPhase}

        patchShebangs "$out/bin" "$out/share/omarchy/bin" "$out/share/omarchy/shell"

        for p in "$out"/bin/omarchy-*; do
          chmod +x "$p"
          if [[ -f "$p" && ! -L "$p" ]]; then
            wrapProgram "$p" \
              --set OMARCHY_PATH "$out/share/omarchy" \
              --prefix PATH : "${lib.makeBinPath attrs.runtimeInputs}" \
              --prefix XDG_DATA_DIRS : "${gsettings-desktop-schemas}/share/gsettings-schemas/${gsettings-desktop-schemas.name}" \
              --run '[ -f /etc/omarchy/install/helpers/browser-policy.sh ] && export OMARCHY_PATH=/etc/omarchy'
          fi
        done

        runHook postInstall
  '';
})
