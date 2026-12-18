{
  options,
  config,
  lib,
  pkgs,
  namespace,
  ...
}:
with lib;
with lib.custom;
let
  cfg = config.custom.roles.desktop;
in
{
  options.custom.roles.desktop = with types; {
    enable = mkBoolOpt false "enable desktop role";
    numlock = mkBoolOpt false "enable numlock";
  };

  config = mkIf cfg.enable {
    custom.cli.terminals.ghostty.enable = true;
    custom.apps.firefox.enable = true;
    custom.services = {
      syncthing.enable = true;
    };
    home.packages = with pkgs; [
      thunderbird
      recoll
      vlc
      wl-clipboard
      keepassxc
      obs-studio
      (lib.lowPrio organicmaps)
      custom.keeper
    ];
    dconf.settings = {
      "org/gnome/desktop/peripherals/keyboard" = mkIf cfg.numlock {
        numlock-state = true;
        remember-numlock-state = true;
      };
      "org/gnome/mutter" = {
        check-alive-timeout = lib.gvariant.mkUint32 60000;
      };
      "org/gnome/shell" = {
        enabled-extensions = [
          "user-theme@gnome-shell-extensions.gcampax.github.com"
          "blur-my-shell@aunetx"
          "caffeine@patapon.info"
          "dash-to-dock@micxgx.gmail.com"
          "gsconnect@andyholmes.github.io"
          "sound-percentage@subashghimire.info.np"
          "syncthing@gnome.2nv2u.com"
          "tactile@lundal.io"
        ];
      };
      "org/gnome/shell/extensions/dash-to-dock" = {
        always-center-icons = true;
        animation-time = 0.10000000000000002;
        apply-custom-theme = false;
        background-color = "rgb(${config.lib.stylix.colors.base00-rgb-r},${config.lib.stylix.colors.base00-rgb-g},${config.lib.stylix.colors.base00-rgb-b})";
        background-opacity = 1.0;
        click-action = "focus-minimize-or-previews";
        custom-background-color = true;
        custom-theme-shrink = true;
        dash-max-icon-size = 36;
        dock-fixed = false;
        dock-position = "BOTTOM";
        extend-height = false;
        height-fraction = 0.9;
        hide-delay = 0.2;
        hide-tooltip = false;
        icon-size-fixed = false;
        intellihide-mode = "FOCUS_APPLICATION_WINDOWS";
        isolate-monitors = true;
        isolate-workspaces = true;
        middle-click-action = "launch";
        pressure-threshold = 50.0;
        running-indicator-style = "METRO";
        scroll-action = "cycle-windows";
        scroll-to-focused-application = true;
        shift-click-action = "minimize";
        shift-middle-click-action = "quit";
        show-apps-always-in-the-edge = false;
        show-apps-at-top = true;
        show-favorites = true;
        show-mounts-network = true;
        show-trash = true;
        transparency-mode = "DEFAULT";
      };
    };
  };
}
