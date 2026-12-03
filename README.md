## Omarchy QuickShell for NixOS

An experimental nix module for Omarchy's QuickShell setup.

Repo layout:

- `modules/omarchy-quickshell-nix/` contains the base package and NixOS module
- `pkgs/` contains packaged plugins exposed as `pkgs.omarchyPlugins`

Quick NixOS example:

```nix
{ lib, pkgs, ... }:
{
  imports = [ ({builtins.fetchGit { url = "https://github.com/detroyejr/omarchy-quickshell-nix"; }) ];

  programs.omarchy-quickshell = {
    enable = true;
    plugins = [ pkgs.omarchyPlugins."omarchy-pihole" ];
    settings.bar.layout.right = lib.mkBefore [ { id = pkgs.omarchyPlugins."omarchy-pihole".id; } ];
  };
}
```

Flake NixOS example:

```nix
{ inputs, lib, pkgs, ... }:
{
  imports = [ inputs.omarchy-quickshell.nixosModules.default ];

  programs.omarchy-quickshell = {
    enable = true;
    plugins = [ pkgs.omarchyPlugins."omarchy-pihole" ];
    settings.bar.layout.right = lib.mkBefore [ { id = pkgs.omarchyPlugins."omarchy-pihole".id; } ];
  };
}
```

To hide an app from the launcher, configure its desktop-entry ID explicitly:

```nix
programs.omarchy-quickshell.launcher.hiddenEntries = [ "Discord" ];
```

### Files (Folio)

The module builds and installs Folio, Omarchy's native file manager, and sets
it as the default handler for directories. `Super+Shift+F` and the legacy
Nautilus launcher commands open Folio. PDF previews, video thumbnails, and
GVfs-backed network browsing need their respective optional packages.

### Omarchy 4.6 apps (Omaview, Plain, Fantasi, Flowtunes)

The module builds and installs the apps Omarchy 4.6 ships alongside Folio:

- **Omaview** is Omarchy's picture viewer and media player, the default
  handler for images, video, and audio.
- **Plain** is Omarchy's config and text file editor, and the default pick
  of `omarchy default editor` (`omarchy default editor plain`).
- **Fantasi** makes images, video clips, and songs with Omarchy's local
  models (`omarchy models`).
- **Flowtunes** plays endless music in the genre you pick, made by the local
  music model.

Game Vibes ships inside the shell package itself; its studio server runs on
Node, which the package provides.

### Voxtype dictation

Enable Voxtype to install its CLI and start its daemon with the graphical
session:

```nix
programs.omarchy-quickshell = {
  enable = true;
  voxtype.enable = true;
};
```

After switching to the new system, download the default Whisper model once:

```bash
voxtype setup --download
```

The daemon starts automatically at graphical-session login. To start it now,
run `systemctl --user restart voxtype.service`; check it with
`systemctl --user status voxtype.service`. Voxtype uses its built-in defaults
unless you create `~/.config/voxtype/config.toml`.
