{
  lib,
  config,
  ...
}:
with lib;
let
  cfg = config.custom.services.avahi;
in
{
  options.custom.services.avahi = {
    enable = mkEnableOption "Enable The Avahi service";
  };

  config = mkIf cfg.enable {
    services.avahi = {
      enable = true;
      nssmdns4 = true;
      settings.publish = {
        disable-publishing = false;
        disable-user-service-publishing = false;
        publish-addresses = true;
        publish-domain = true;
        publish-hinfo = true;
        publish-workstation = true;
      };
    };
  };
}
