{ config, ... }:

{
  services.shiori = {
    enable = true;
    port = 9091;
    address = "127.0.0.1";
  };

  services.nginx.virtualHosts."shiori.auri.dedyn.io" = {
    useACMEHost = "auri.dedyn.io";
    forceSSL = true;
    locations."/".proxyPass = "http://127.0.0.1:${toString config.services.shiori.port}";
  };
}
