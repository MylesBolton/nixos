{
  lib,
  pkgs,
  config,
  inputs,
  namespace,
  ...
}:
with lib;
with lib.custom;
let
  cfg = config.custom.styles.stylix;
in
{
  imports = with inputs; [
    stylix.homeModules.stylix
  ];

  options.custom.styles.stylix = with types; {
    enable = mkBoolOpt false "Enable stylix";
    wallpaper = mkOpt str "jellyfish" "wallpaper name";
  };

  config = lib.mkIf cfg.enable {
    stylix = {
      enable = true;
      autoEnable = true;
      # Home Manager master (27.05) is ahead of upstream Stylix's release.nix (26.11).
      enableReleaseChecks = false;
      # Overlays (nixos-icons, gtksourceview) are already applied at the NixOS level
      # and shared via home-manager.useGlobalPkgs = true.
      overlays.enable = false;
      # Rofi is unused; disabling avoids upstream Stylix's deprecated `programs.rofi.font` warning.
      targets.rofi.enable = false;
      # River is unused; disabling avoids upstream Stylix's deprecated `wayland.windowManager.river.settings` warning.
      targets.river.enable = false;
      base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";

      image = pkgs.custom.wallpapers.${cfg.wallpaper};

      cursor = {
        name = "Bibata-Modern-Classic";
        package = pkgs.bibata-cursors;
        size = 24;
      };

      fonts = {
        serif = {
          package = pkgs.atkinson-hyperlegible-next;
          name = "Atkinson Hyperlegible Next";
        };

        sansSerif = {
          package = pkgs.atkinson-hyperlegible-next;
          name = "Atkinson Hyperlegible Next";
        };

        monospace = {
          package = pkgs.atkinson-hyperlegible-mono;
          name = "Atkinson Hyperlegible Mono";
        };

        emoji = {
          package = pkgs.openmoji-color;
          name = "OpenMoji Color";
        };
      };

      opacity = {
        applications = 0.95;
        terminal = 0.85;
        desktop = 1.0;
        popups = 0.95;
      };

      polarity = "dark";
    };
  };
}
