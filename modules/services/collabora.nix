{
  services.collabora-online = {
    enable = true;
    aliasGroups = [
      { host = "https://cloud.weiligmann.net:443"; }
      { host = "https://cloud.dpsg-ostbevern.de:443"; }
    ];
    settings = {
      ssl = { enable = false; termination = true; };  # TLS macht nginx
      net.listen = "loopback";
      storage.wopi."@allow" = true;
    };
  };
  services.caddy.virtualHosts."collaboraoffice.weiligmann.net" = {
    serverAliases = [ "collaboraoffice.robwei.me" ];
    extraConfig = ''
      @collabora path /browser* /hosting/discovery* /hosting/capabilities* /cool/*
      reverse_proxy @collabora [::1]:9980
    '';
  };
}
