{
  services.caddy = {
    enable = true;
    email = "admin+letsencyrpt@robwei.me";  # für Let's Encrypt
  };

  networking.firewall = {
    allowedTCPPorts = [ 80 443 ];
    allowedUDPPorts = [ 443 ];    # HTTP/3
  };
}
