{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.omarchy-quickshell;

  settingType = lib.types.attrsOf lib.types.anything;

  # Only themes with published loops get animated wallpapers.
  themesBackgroundsSrc = pkgs.fetchFromGitHub {
    owner = "omacom";
    repo = "omarchy-themes-backgrounds";
    rev = "v2026.12.01";
    hash = "sha256-L21F5bg6/A1Fjy1yEtdoakQRO3EXQ7zpgr0lPMR8LNg=";
  };

  themesLoopsSrc = pkgs.fetchFromGitHub {
    owner = "omacom";
    repo = "omarchy-themes-loops";
    rev = "v2026.11.30";
    hash = "sha256-+yiM7bDh5kZHvI837ea1TarqB5P6cv/hyxmGoRplLYs=";
  };

  pluginPackageType = lib.mkOptionType {
    name = "omarchy-plugin-package";
    description = "Omarchy plugin package";
    check = value: lib.isDerivation value && value ? passthru && value.passthru ? omarchyPlugin;
  };

  pluginType = lib.types.submodule (
    { config, ... }: {
      options = {
        name = lib.mkOption {
          type = lib.types.str;
          default = config.repo;
          defaultText = lib.literalExpression "repo";
          description = "Directory name to install the plugin under inside the Omarchy package.";
        };

        owner = lib.mkOption {
          type = lib.types.str;
          example = "acme";
          description = "GitHub owner for the plugin repository.";
        };

        repo = lib.mkOption {
          type = lib.types.str;
          example = "omarchy-weather";
          description = "GitHub repository name for the plugin.";
        };

        rev = lib.mkOption {
          type = lib.types.str;
          example = "main";
          description = "Git revision, tag, or branch to fetch.";
        };

        hash = lib.mkOption {
          type = lib.types.str;
          example = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA=";
          description = "Fixed-output hash for the fetched GitHub source.";
        };

      };
    }
  );

  finalPackage = cfg.package.override {
    extraPlugins = cfg.plugins;
    shellConfig = builtins.toJSON cfg.settings;
    enableMenu = cfg.menu.enable;
    enableBackground = cfg.background.enable;
    themeAssets = lib.optionalAttrs cfg.background.assets.enable {
      backgrounds = themesBackgroundsSrc;
      loops = themesLoopsSrc;
    };

    launcherHiddenEntries = cfg.launcher.hiddenEntries;
  };

  omarchyPlymouth = pkgs.runCommand "omarchy-plymouth-theme" { } ''
    install -d "$out/share/plymouth/themes/omarchy"
    cp -r "${finalPackage}/share/omarchy/default/plymouth/." "$out/share/plymouth/themes/omarchy/"
    substituteInPlace "$out/share/plymouth/themes/omarchy/omarchy.plymouth" \
      --replace-fail "/usr/share/plymouth/themes/omarchy" "/etc/plymouth/themes/omarchy"
  '';

in
{
  options.programs.omarchy-quickshell = {
    enable = lib.mkEnableOption "the Omarchy Quickshell package and session environment";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.callPackage ./omarchy.nix {
        omasnap = pkgs.callPackage ./omasnap.nix { };
        folio = pkgs.callPackage ../../apps/folio.nix { };
        plain = pkgs.callPackage ../../apps/plain.nix { };
        screensaverPackage = pkgs.callPackage ./omarchy-screensaver.nix { };
        titlebarsPackage = pkgs.callPackage ./omarchy-hyprland-titlebars.nix { };
      };
      defaultText = lib.literalExpression ''
        pkgs.callPackage ./omarchy.nix {
          omasnap = pkgs.callPackage ./omasnap.nix { };
          folio = pkgs.callPackage ../../apps/folio.nix { };
          plain = pkgs.callPackage ../../apps/plain.nix { };
          screensaverPackage = pkgs.callPackage ./omarchy-screensaver.nix { };
          titlebarsPackage = pkgs.callPackage ./omarchy-hyprland-titlebars.nix { };
        }
      '';
      description = ''
        Base Omarchy shell package. It must support `override` with the
        `extraPlugins` and `shellConfig` arguments.
      '';
    };

    menu.enable = lib.mkEnableOption "enable the menu system for omarchy";

    background = {
      enable = lib.mkEnableOption "enable omarchy's themeing system";

      assets = {
        enable = lib.mkEnableOption ''
          include the built-in theme stills and curated wallpaper loops;
          only themes with published loops are animated
        '';
      };
    };

    voxtype = {
      enable = lib.mkEnableOption "Voxtype dictation support";

      package = lib.mkOption {
        type = lib.types.package;
        default = pkgs.voxtype;
        defaultText = lib.literalExpression "pkgs.voxtype";
        description = "Voxtype package used by the dictation daemon and CLI.";
      };
    };

    owe = {
      # The daemon starts at login; owe-render starts only when a loop plays.
      enable = (lib.mkEnableOption "the owe video wallpaper engine") // {
        default = true;
      };

      package = lib.mkOption {
        type = lib.types.package;
        default = pkgs.owe;
        defaultText = lib.literalExpression "pkgs.owe";
        description = "owe package providing the owed daemon, renderer and CLI.";
      };
    };

    launcher.hiddenEntries = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "Discord" ];
      description = ''
        Desktop-entry IDs to hide from the launcher by default. IDs are the
        desktop file name without the `.desktop` suffix.
      '';
    };

    plugins = lib.mkOption {
      type = lib.types.listOf (lib.types.either pluginPackageType pluginType);
      default = [ ];
      example = lib.literalExpression ''
        with pkgs.omarchyPlugins; [
          myPlugin
          anotherPlugin
        ]
      '';
      description = ''
        Omarchy plugins bundled into `$OMARCHY_PATH/shell/plugins`.
        Entries can either be plugin packages from `pkgs.omarchyPlugins` or
        inline GitHub fetch definitions.
      '';
    };

    settings = lib.mkOption {
      default = { };
      description = "Typed defaults for Omarchy's `shell.json`.";
      type = lib.types.submodule {
        options = {
          version = lib.mkOption {
            type = lib.types.int;
            default = 1;
            description = "Top-level shell.json schema version.";
          };

          idle = {
            screensaver = lib.mkOption {
              type = lib.types.nullOr lib.types.int;
              default = 150;
              description = "Seconds before the screensaver starts.";
            };

            lock = lib.mkOption {
              type = lib.types.nullOr lib.types.int;
              default = 300;
              description = "Seconds before the session locks.";
            };
          };

          bar = {
            id = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = null;
              example = "omarchy.bar";
              description = "Active bar plugin id for the default shell.json.";
            };

            position = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = "top";
              example = "bottom";
              description = "Bar position for the default shell.json.";
            };

            transparent = lib.mkOption {
              type = lib.types.nullOr lib.types.bool;
              default = false;
              description = "Whether the default bar starts transparent.";
            };

            centerAnchor = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = "omarchy.clock";
              example = "omarchy.clock";
              description = "Widget id the default bar centers around.";
            };

            layout = {
              left = lib.mkOption {
                type = lib.types.nullOr (lib.types.listOf settingType);
                default = null;
                description = "Default left bar section entries.";
              };

              center = lib.mkOption {
                type = lib.types.nullOr (lib.types.listOf settingType);
                default = null;
                description = "Default center bar section entries.";
              };

              centerEnd = lib.mkOption {
                type = lib.types.nullOr (lib.types.listOf settingType);
                default = null;
                description = "Default center-end bar section entries.";
              };

              right = lib.mkOption {
                type = lib.types.nullOr (lib.types.listOf settingType);
                default = null;
                description = "Default right bar section entries.";
              };
            };
          };

          dock = {
            position = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = "bottom";
              example = "top";
              description = "Dock position for the default shell.json.";
            };

            background = lib.mkOption {
              type = lib.types.nullOr lib.types.str;
              default = "auto";
              example = "none";
              description = "Dock background for the default shell.json.";
            };

            pinned = lib.mkOption {
              type = lib.types.nullOr (lib.types.listOf lib.types.str);
              default = [
                "folio"
                "omarchy-browser"
                "omarchy-terminal"
                "omarchy-agent"
                "omacalc"
                "omawrite"
                "cliamp"
                "Game Vibes"
              ];
              description = ''
                Desktop-entry IDs pinned to the dock by default. Entries
                whose apps are not installed are left out of the dock.
              '';
            };
          };

          plugins = lib.mkOption {
            type = lib.types.nullOr (lib.types.listOf settingType);
            default = [ ];
            description = "Default top-level `plugins[]` entries in shell.json.";
          };

          disabledPlugins = lib.mkOption {
            type = lib.types.nullOr (lib.types.listOf lib.types.str);
            default = null;
            description = "Built-in non-widget plugins to disable by default.";
          };
        };

        config = {
          bar.layout.left = [
            { id = "omarchy.menu"; }
            { id = "omarchy.workspaces"; }
          ];

          bar.layout.center = [
            { id = "omarchy.indicators"; }
            {
              id = "omarchy.clock";
              format = "dddd HH:mm";
              formatAlt = "d MMMM 'W'ww yyyy";
              verticalFormat = "HH\n—\nmm";
            }
            { id = "omarchy.keyboard-layout"; }
            { id = "omarchy.weather"; }
            { id = "omarchy.system-update"; }
          ];

          bar.layout.centerEnd = [ { id = "omarchy.elsewhen"; } ];

          bar.layout.right = [
            { id = "omarchy.tray"; }
            { id = "omarchy.agents"; }
            { id = "omarchy.bluetooth"; }
            { id = "omarchy.network"; }
            { id = "omarchy.audio"; }
            { id = "omarchy.monitor"; }
            { id = "omarchy.power"; }
          ];
        };
      };
      example = {
        bar = {
          position = "bottom";
          transparent = true;
          layout.left = [
            { id = "omarchy.menu"; }
            { id = "omarchy.workspaces"; }
          ];
        };
        plugins = [
          {
            id = "community.weather-extra";
            units = "metric";
          }
        ];
        disabledPlugins = [ "omarchy.notifications" ];
      };
    };

    finalPackage = lib.mkOption {
      type = lib.types.package;
      readOnly = true;
      description = "Resolved Omarchy shell package with declarative plugins and default shell.json overrides applied.";
    };

  };

  config = lib.mkIf cfg.enable {
    nixpkgs.overlays = [
      (
        final: prev:
        let
          apps = import ../../apps { inherit (final) callPackage; };
        in
        apps
        // {
          # quickshell's Qt ships no WebP image plugin (qtbase carries only
          # png/jpeg/gif/bmp/ico and qtsvg adds svg), but the shell's
          # background, its lock screen and its image pickers all decode
          # raw .webp files. Without qtimageformats every webp still and
          # preview draws nothing and logs "Unsupported image format".
          quickshell = prev.quickshell.overrideAttrs (old: {
            buildInputs = old.buildInputs ++ [ final.qt6.qtimageformats ];
          });
          aether = final.callPackage ./aether.nix { };
          omarchy-screensaver = final.callPackage ./omarchy-screensaver.nix { };
          omasnap = final.callPackage ./omasnap.nix { };
          omarchy-hyprland-titlebars = final.callPackage ./omarchy-hyprland-titlebars.nix { };
          omarchy-quickshell = final.callPackage ./omarchy.nix {
            inherit (final) omasnap;
            screensaverPackage = final.omarchy-screensaver;
            titlebarsPackage = final.omarchy-hyprland-titlebars;
          };
          owe = final.callPackage ./owe.nix { };
          omarchyPlugins = import ../../pkgs {
            inherit (final) lib;
            pkgs = final;
          };
          ttfx = final.callPackage ./ttfx.nix { };
        }
      )
    ];
    programs.omarchy-quickshell.finalPackage = finalPackage;

    # Match Omarchy's boot splash by default. A host can select another
    # Plymouth theme or disable Plymouth; append the quieting parameters
    # alongside any host kernel parameters.
    boot = {
      kernelParams = lib.mkAfter [
        "quiet"
        "loglevel=0"
        "systemd.show_status=false"
        "rd.udev.log_level=0"
        "vt.global_cursor_default=0"
      ];
      plymouth = {
        enable = lib.mkDefault true;
        theme = lib.mkDefault "omarchy";
        themePackages = [ omarchyPlymouth ];
      };
    };

    programs.chromium.enable = true;
    xdg.mime.defaultApplications."inode/directory" = [ "folio.desktop" ];

    # The power panel lists and switches power profiles through
    # powerprofilesctl, and its battery state comes from UPower over D-Bus
    # (as omarchy-powerprofiles-set's AC/battery autodetect does through
    # busctl). Both are on upstream's base install. mkDefault so a machine
    # can still hand the job to TLP instead.
    services.power-profiles-daemon.enable = lib.mkDefault true;
    services.upower.enable = lib.mkDefault true;

    # Upstream grants wheel a passwordless write of the boot splash and login
    # screen colors (etc/sudoers.d/omarchy-theme-splash), because theme
    # switching is a menu action with no terminal to carry a password prompt.
    # The command is the package's own path here, and the arguments stay
    # spelled out as four six-digit hex colors so the grant covers nothing else.
    security.sudo.extraRules = [
      {
        groups = [ "wheel" ];
        commands = [
          {
            command =
              "${finalPackage}/bin/omarchy-theme-set-splash-colors"
              + " [0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]"
              + " [0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]"
              + " [0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]"
              + " [0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f][0-9a-f]";
            options = [ "NOPASSWD" ];
          }
        ];
      }
    ];

    environment.systemPackages = [
      pkgs.aether
      cfg.finalPackage
      pkgs.folio
      pkgs.omaview
      pkgs.plain
      pkgs.fantasi
      pkgs.flowtunes
      pkgs.hicolor-icon-theme
      pkgs.quickshell
      # The activation script copies share/omarchy's scripts to /etc/omarchy
      # unwrapped, and their omarchy-shell IPC socket fast path shells out to
      # socat: the package's wrapped binaries carry it, that copy does not.
      pkgs.socat
      # omarchy-menu-images thumbnails video backgrounds with ffmpegthumbnailer,
      # without which mp4 rows show no preview and then leave the switcher.
      pkgs.ffmpegthumbnailer
      # The same script sizes still thumbnails with vipsthumbnail from the
      # vips package, without which every preview in the picker is blank.
      pkgs.vips
      pkgs.xdg-terminal-exec
      pkgs.chromium
      pkgs.ttfx
      pkgs.hype
      pkgs.signed
      pkgs.disktree
      pkgs.monologue
    ]
    ++ lib.optional (lib.meta.availableOn pkgs.stdenv.hostPlatform pkgs.gliff) pkgs.gliff
    ++ lib.optional cfg.voxtype.enable cfg.voxtype.package
    ++ lib.optional cfg.owe.enable cfg.owe.package;

    systemd.user.services.owed = lib.mkIf cfg.owe.enable {
      description = "owe wallpaper engine daemon";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      # Upstream's unit resolves the boot intro through Omarchy's helper, which
      # sits behind OMARCHY_PATH; a missing helper leaves startup unchanged.
      environment.OMARCHY_PATH = "/etc/omarchy";
      # owed also spawns omarchy-shell from there to hand the background to
      # the shell, and that script's socat socket fast path and qs ipc fallback
      # need a PATH beyond the user unit's default: without it every handoff
      # retry failed with "omarchy-shell is not responding" and owe-render kept
      # drawing the still.
      path = [
        pkgs.socat
        pkgs.quickshell
      ];
      serviceConfig = {
        Type = "simple";
        ExecStart =
          let
            owed = "${cfg.owe.package}/bin/owed";
            introResolver = ''"$$OMARCHY_PATH/bin/omarchy-theme-bg-boot-intro" --resolve-startup'';
          in
          "-/bin/sh -c 'exec ${owed} --prepare-intro \"$(${introResolver} 2>/dev/null)\"'";
        KillMode = "mixed";
        Restart = "on-failure";
        RestartSec = 2;
      };
    };

    systemd.user.services.voxtype = lib.mkIf cfg.voxtype.enable {
      description = "Voxtype dictation daemon";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [
        "graphical-session.target"
        "pipewire.service"
        "pipewire-pulse.service"
      ];
      serviceConfig = {
        Type = "simple";
        ExecStart = "${cfg.voxtype.package}/bin/voxtype -q daemon";
        Restart = "on-failure";
        RestartSec = 5;
      };
    };

    fonts = {
      enableDefaultPackages = true;
      packages = lib.mkBefore [
        pkgs.nerd-fonts.iosevka
        finalPackage
      ];

      fontDir.enable = true;
      fontconfig = {
        defaultFonts = {
          serif = lib.mkAfter [ "Iosevka" ];
          sansSerif = lib.mkAfter [ "Iosevka" ];
          monospace = lib.mkAfter [ "Iosevka" ];
        };
      };
    };

    system.activationScripts.omarchyPath.text = ''
      mkdir -p /etc/omarchy \
        && cp -r ${cfg.finalPackage}/share/omarchy/* /etc/omarchy \
        && chmod -R 777 /etc/omarchy
    '';

    security.pam.services.omarchy-lock-password.text = ''
      #%PAM-1.0
      auth       required                    pam_faillock.so preauth silent deny=10 unlock_time=120
      -auth      [success=2 default=ignore]  pam_systemd_home.so
      auth       [success=1 default=bad]     pam_unix.so try_first_pass nullok
      auth       [default=die]               pam_faillock.so authfail deny=10 unlock_time=120
      auth       optional                    pam_permit.so
      auth       required                    pam_env.so
      auth       required                    pam_faillock.so authsucc
      account    include                     system-local-login
    '';

    security.pam.services.omarchy-lock-fingerprint = lib.mkIf config.services.fprintd.enable {
      fprintAuth = true;
      text = lib.mkIf config.services.fprintd.enable ''
        #%PAM-1.0
        auth       required                    ${pkgs.fprintd}/lib/security/pam_fprintd.so
        account    include                     system-local-login
      '';
    };
  };
}
