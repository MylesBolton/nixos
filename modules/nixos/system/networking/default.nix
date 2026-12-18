{
  options,
  config,
  pkgs,
  lib,
  namespace,
  ...
}:
with lib;
with lib.custom;
let
  cfg = config.custom.system.networking;
in
{
  options.custom.system.networking = with types; {
    enable = mkBoolOpt false "Whether or not to manage networking settings.";
  };

  config = mkIf cfg.enable {
    # Prevent nixos-facter from enabling dhcpcd alongside NetworkManager
    facter.detected.dhcp.enable = lib.mkDefault false;

    # Don't block boot for 60s waiting for all interfaces to get DHCP
    systemd.services.NetworkManager-wait-online.enable = lib.mkDefault false;

    networking = {
      nameservers = [
        "1.1.1.1#one.one.one.one"
        "1.0.0.1#one.one.one.one"
        "2606:4700:4700::1111#one.one.one.one"
        "2606:4700:4700::1001#one.one.one.one"
      ];
      networkmanager.enable = true;
      firewall.enable = true;
    };

    boot.kernel.sysctl = {
      "net.ipv4.tcp_fastopen" = 3;
      "net.ipv4.tcp_congestion_control" = "bbr";
      "net.core.default_qdisc" = "fq";
    };

    services.resolved = {
      enable = true;
      settings = {
        Resolve = {
          DNSSEC = "true";
          Domains = [ "~." ];
          FallbackDNS = [ ];
          DNSOverTLS = "yes";
        };
      };
    };
  };
}
