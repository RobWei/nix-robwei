{ config, disko, ... }:
let
  cfg = config.robwei.bgp;
in
{
  imports = [
    disko.nixosModules.disko
    ../../modules/server.nix
    ../../modules/vultr.nix
    ../../modules/disk.nix
    ../../modules/services/bgp.nix
  ];

  robwei.bgp = {
    loopback4 = "44.31.136.0";
    loopback6 = "2a0f:5707:aa20::1";
    vrfTable = 1337;
  };

  disko.devices.disk.main.device = "/dev/vda";

  systemd.network.networks."10-wan".address =
    [ "2001:19f0:6c01:244c:5400:3ff:fe1e:d03e/64" ];

  # Weiterleitung zwischen Haupttabelle und VRF
  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1;
    "net.ipv6.conf.all.forwarding" = 1;
  };

  # VRF für die eigenen Netze
  systemd.network.netdevs."15-vrf-asn" = {
    netdevConfig = { Kind = "vrf"; Name = "vrf-asn"; };
    vrfConfig.Table = cfg.vrfTable;
  };
  systemd.network.networks."15-vrf-asn".matchConfig.Name = "vrf-asn";

  # Loopback für eigene Adressen, hängt im VRF
  systemd.network.netdevs."20-asn0".netdevConfig = {
    Kind = "dummy";
    Name = "asn0";
  };
  systemd.network.networks."20-asn0" = {
    matchConfig.Name = "asn0";
    networkConfig.VRF = "vrf-asn";
    address = [ "${cfg.loopback4}/32" "${cfg.loopback6}/128" ];
  };

  system.stateVersion = "26.11";
}
