{
  lib,
  pkgs,
  config,
  inputs,
  namespace,
  osConfig ? { },
  ...
}:
with lib;
with lib.custom;
let
  cfg = config.custom.styles.stylix;
  isStandalone = osConfig == { };
in
{
  # When Home Manager runs as a NixOS module, Stylix is auto-imported via
  # `stylix.homeManagerIntegration.autoImport = true` at the NixOS level.
  imports = lib.optionals isStandalone [
    inputs.stylix.homeModules.stylix
  ];

  options.custom.styles.stylix = with types; {
    enable = mkBoolOpt true "Enable stylix";
    wallpaper = mkOpt str "jellyfish" "wallpaper name";
  };

  config = lib.mkIf cfg.enable {
    stylix = lib.mkMerge [
      {
        # Preserve Catppuccin Mocha even when a user overrides `stylix.image`
        # (Stylix's followSystem skips base16Scheme when system and user images differ).
        base16Scheme = lib.mkDefault "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";
        image = pkgs.custom.wallpapers.${cfg.wallpaper};

        # Rofi is unused; disabling avoids upstream Stylix's deprecated `programs.rofi.font` warning.
        targets.rofi.enable = false;
        # River is unused; disabling avoids upstream Stylix's deprecated `wayland.windowManager.river.settings` warning.
        targets.river.enable = false;
        # NixOS GNOME sets qt.platformTheme = "gnome", which Stylix's HM qt module doesn't support.
        targets.qt.platform = "qtct";
      }

      # Standalone Home Manager fallback (when not following a NixOS system config).
      (lib.mkIf isStandalone {
        enable = true;
        autoEnable = true;
        # Home Manager master (27.05) is ahead of upstream Stylix's release.nix (26.11).
        enableReleaseChecks = false;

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
      })
    ];
  };
}
