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
  cfg = config.custom.apps.radicle;
in
{
  options.custom.apps.radicle = {
    enable = mkEnableOption "enable Radicle";
  };

  config = mkIf cfg.enable {
    programs.radicle.enable = true;

    services.radicle.node.enable = true;

    home.packages = with pkgs; [
      radicle-desktop
    ];

    programs.vscode.profiles.default.extensions = mkIf config.custom.apps.vscode.enable (
      with pkgs.vscode-marketplace;
      [
        radicle-ide-plugins-team.radicle
      ]
    );
  };
}
