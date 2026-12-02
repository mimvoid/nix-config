{ config, pkgs, ... }:

{
  services.szurubooru = {
    enable = true;
    client.package = pkgs.unstable.szurubooru.client;
    server = {
      port = 9000;
      package = pkgs.unstable.szurubooru.server;
      settings = {
        name = "refbooru";
        domain = "https://booru.auri.dedyn.io";
        secretFile = config.sops.secrets."szurubooru/secret".path;
        delete_source_files = "yes";
      };
    };
    database = {
      name = "boorubase";
      port = config.services.postgresql.settings.port;
      passwordFile = config.sops.secrets."szurubooru/database_password".path;
    };
  };

  services.postgresql = {
    enable = true;
    enableTCPIP = true;
  };

  services.nginx.virtualHosts."booru.auri.dedyn.io" = {
    useACMEHost = "auri.dedyn.io";
    forceSSL = true;
    locations = {
      "/api/".proxyPass = "http://localhost:${toString config.services.szurubooru.server.port}/";
      "/data/".root = config.services.szurubooru.dataDir;
      "/" = {
        root = config.services.szurubooru.client.package;
        tryFiles = "$uri /index.htm";
      };
    };
  };

  sops.secrets."szurubooru/secret" = { };
  sops.secrets."szurubooru/database_password" = { };
}
