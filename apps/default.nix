{ callPackage }:
{
  hype = callPackage ./hype.nix { };
  signed = callPackage ./signed.nix { };
  disktree = callPackage ./disktree.nix { };
  monologue = callPackage ./monologue.nix { };
  gliff = callPackage ./gliff.nix { };
  folio = callPackage ./folio.nix { };
  omaview = callPackage ./omaview.nix { };
  plain = callPackage ./plain.nix { };
  fantasi = callPackage ./fantasi.nix { };
  flowtunes = callPackage ./flowtunes.nix { };
  aether = callPackage ./aether.nix { };
  omarchy-screensaver = callPackage ./omarchy-screensaver.nix { };
  omasnap = callPackage ./omasnap.nix { };
  omarchy-hyprland-titlebars = callPackage ./omarchy-hyprland-titlebars.nix { };
  owe = callPackage ./owe.nix { };
  ttfx = callPackage ./ttfx.nix { };
}
