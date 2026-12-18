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
    nameservers = mkOpt (listOf str) [
      "9.9.9.9#dns.quad9.net"
      "149.112.112.112#dns.quad9.net"
      "2620:fe::fe#dns.quad9.net"
      "2620:fe::9#dns.quad9.net"
    ] "DNS nameservers to use with systemd-resolved (defaults to Quad9 DoT).";
  };

  config = mkIf cfg.enable {
    # Prevent nixos-facter from enabling dhcpcd alongside NetworkManager
    facter.detected.dhcp.enable = lib.mkDefault false;

    # Don't block boot for 60s waiting for all interfaces to get DHCP
    systemd.services.NetworkManager-wait-online.enable = lib.mkDefault false;

    networking = {
      nameservers = cfg.nameservers;
      networkmanager.enable = true;
      firewall.enable = true;
    };

    boot.kernelModules = [ "tcp_bbr" ];

    boot.kernel.sysctl = {
      "net.ipv4.tcp_fastopen" = 3;
      "net.ipv4.tcp_congestion_control" = "bbr";
      "net.core.default_qdisc" = "fq";
    };

    services.resolved = {
      enable = true;
      settings = {
        Resolve = {
          DNSSEC = "allow-downgrade";
          Domains = [ "~." ];
          FallbackDNS = [ ];
          DNSOverTLS = "opportunistic";
          MulticastDNS = "no";
        };
      };
    };
  };
}
