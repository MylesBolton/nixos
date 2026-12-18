{
  lib,
  pkgs,
  config,
  namespace,
  ...
}:
with lib;
with lib.custom;
let
  cfg = config.custom.styles.stylix;
in
{
  options.custom.styles.stylix = with types; {
    enable = mkBoolOpt true "Enable stylix";
    wallpaper = mkOpt str "jellyfish" "wallpaper name";
  };

  config = lib.mkIf cfg.enable {
    stylix = {
      enable = true;
      autoEnable = true;
      # NixOS unstable (27.05) is ahead of upstream Stylix's release.nix (26.11).
      enableReleaseChecks = false;
      base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";
      image = pkgs.custom.wallpapers.${cfg.wallpaper};
      homeManagerIntegration.autoImport = true;
      homeManagerIntegration.followSystem = true;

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
