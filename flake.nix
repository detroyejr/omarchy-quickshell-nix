{
  description = "Flake packaging Omarchy Quickshell with declarative NixOS integration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      lib = nixpkgs.lib;
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forEachSystem = lib.genAttrs systems;
      omarchyAppsOverlay = final: _prev: import ./apps { inherit (final) callPackage; };

    in
    {
      packages = forEachSystem (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [
              omarchyAppsOverlay
              (final: _prev: {
                omarchy-quickshell = final.callPackage ./modules/omarchy-quickshell-nix/omarchy.nix {
                  inherit (final) omasnap;
                  screensaverPackage = final.omarchy-screensaver;
                  titlebarsPackage = final.omarchy-hyprland-titlebars;
                };
                omarchyPlugins = import ./pkgs {
                  inherit (final) lib;
                  pkgs = final;
                };
              })
            ];
          };
          omarchy-quickshell = pkgs.omarchy-quickshell;
        in
        {
          inherit (pkgs)
            aether
            omarchy-screensaver
            omasnap
            omarchy-hyprland-titlebars
            hype
            signed
            disktree
            monologue
            folio
            omaview
            plain
            fantasi
            flowtunes
            owe
            ;
          inherit (pkgs) gliff;
          inherit (pkgs) ttfx;
          inherit omarchy-quickshell;
          default = omarchy-quickshell;
        }
      );

      formatter = forEachSystem (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        pkgs.nixfmt
      );

      overlays.default = (
        final: _prev:
        let
          apps = import ./apps { inherit (final) callPackage; };
        in
        apps
        // {
          omarchy-quickshell = final.callPackage ./modules/omarchy-quickshell-nix/omarchy.nix {
            inherit (final) omasnap;
            screensaverPackage = final.omarchy-screensaver;
            titlebarsPackage = final.omarchy-hyprland-titlebars;
          };
          omarchyPlugins = import ./pkgs {
            inherit (final) lib;
            pkgs = final;
          };
        }
      );

      omarchyPlugins = forEachSystem (
        system:
        let
          pkgs = import nixpkgs {
            inherit system;
            overlays = [
              omarchyAppsOverlay
              (final: _prev: {
                omarchy-quickshell = final.callPackage ./modules/omarchy-quickshell-nix/omarchy.nix {
                  inherit (final) omasnap;
                  screensaverPackage = final.omarchy-screensaver;
                  titlebarsPackage = final.omarchy-hyprland-titlebars;
                };
                omarchyPlugins = import ./pkgs {
                  inherit (final) lib;
                  pkgs = final;
                };
              })
            ];
          };
        in
        pkgs.omarchyPlugins
      );

      nixosModules = {
        default = import ./modules/omarchy-quickshell-nix;
        omarchy-quickshell = self.nixosModules.default;
      };
    };
}
