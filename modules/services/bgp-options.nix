{ lib, ... }:
{
  options.robwei.bgp = {
    loopback4 = lib.mkOption {
      type = lib.types.str;
      description = "IPv4 auf asn0, zugleich Router-ID";
    };
    loopback6 = lib.mkOption {
      type = lib.types.str;
      description = "IPv6 auf asn0";
    };
    vrfTable = lib.mkOption {
      type = lib.types.ints.positive;
      description = "Routing-Tabelle des VRF";
    };
  };
}
