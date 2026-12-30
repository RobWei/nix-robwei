{ disko, ... }:
{
  imports = [
    disko.nixosModules.disko
    ../../modules/server.nix
    ../../modules/hetzner-cloud.nix
    ../../modules/hetzner-disk.nix
    ../../modules/services/webserver.nix
    ../../modules/services/collabora.nix
  ];
  services.caddy.virtualHosts."weiligmann.net" = {
    serverAliases = [ "www.weiligmann.net" "robwei.me" "www.robwei.me" ];
    extraConfig = ''
      root * /var/www/weiligmann
      file_server
    '';
  };

  systemd.network.networks."10-wan".address =
    [ "2a01:4f8:c012:545d::1/64" ];
  system.stateVersion = "26.11";
}
