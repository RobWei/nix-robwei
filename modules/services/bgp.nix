{ config, sops-nix, ... }:
let
  cfg = config.robwei.bgp;
in
{
  imports = [
    sops-nix.nixosModules.sops
    ./bgp-options.nix
  ];

  sops.secrets.bgp_md5 = {
    sopsFile = ../../secrets/vultr.yaml;
    reloadUnits = [ "bird.service" ];
  };
  sops.templates."bgp-secrets.conf" = {
    owner = "bird";
    content = ''
      define VULTR_MD5 = "${config.sops.placeholder.bgp_md5}";
    '';
  };
  environment.etc."bird/bgp-secrets.conf".source =
    config.sops.templates."bgp-secrets.conf".path;

  services.bird = {
    enable = true;
    # Platzhalter nur für die Syntaxprüfung beim Bauen
    preCheckConfig = ''
      echo 'define VULTR_MD5 = "dummy";' > bgp-secrets.conf
    '';
    config = ''
      log syslog all;
      router id ${cfg.loopback4};
      include "bgp-secrets.conf";

      define OWN_AS = 207622;

      ipv4 table vrf4;
      ipv6 table vrf6;

      protocol device { }

      # Haupttabelle: Default-Route lernen, eigene Netze ins VRF schicken
      protocol kernel kernel4 {
        persist;
        learn;
        ipv4 { import where net = 0.0.0.0/0; export where source = RTS_STATIC; };
      }
      protocol kernel kernel6 {
        persist;
        learn;
        ipv6 { import where net = ::/0; export where source = RTS_STATIC; };
      }
      protocol static static4 {
        ipv4;
        route 44.31.136.0/24 via "vrf-asn";
      }
      protocol static static6 {
        ipv6;
        route 2a0f:5707:aa20::/44 via "vrf-asn";
      }

      # Leak: nur die Default-Route geht ins VRF
      protocol pipe leak4 {
        table master4;
        peer table vrf4;
        import none;
        export where net = 0.0.0.0/0;
      }
      protocol pipe leak6 {
        table master6;
        peer table vrf6;
        import none;
        export where net = ::/0;
      }

      # Unbenutzte eigene Adressen im VRF verwerfen
      protocol static vrf_static4 {
        ipv4 { table vrf4; };
        route 44.31.136.0/24 unreachable;
      }
      protocol static vrf_static6 {
        ipv6 { table vrf6; };
        route 2a0f:5707:aa20::/44 unreachable;
      }

      # VRF-Tabellen in die Kernel-Tabelle des VRF schreiben
      protocol kernel vrf_kernel4 {
        persist;
        kernel table ${toString cfg.vrfTable};
        ipv4 { table vrf4; import none; export all; };
      }
      protocol kernel vrf_kernel6 {
        persist;
        kernel table ${toString cfg.vrfTable};
        ipv6 { table vrf6; import none; export all; };
      }

      # Upstream Vultr
      protocol bgp vultr4 {
        local 45.32.155.104 as OWN_AS;
        neighbor 169.254.169.254 as 64515;
        multihop 2;
        password VULTR_MD5;
        ipv4 {
          import none;
          export where net = 44.31.136.0/24;
          next hop self;
        };
      }
      protocol bgp vultr6 {
        local 2001:19f0:6c01:244c:5400:3ff:fe1e:d03e as OWN_AS;
        neighbor 2001:19f0:ffff::1 as 64515;
        multihop 2;
        password VULTR_MD5;
        ipv6 {
          import none;
          export where net = 2a0f:5707:aa20::/44;
          next hop self;
        };
      }
    '';
  };
}
