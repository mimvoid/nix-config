{ config, pkgs, ... }:

{
  imports = [
    ./_monbooru.nix
    ./_monloader.nix
  ];

  services.monbooru = {
    enable = true;
    package = pkgs.voids.monbooru;
    settings = {
      server.base_url = "http://monbooru.auri.dedyn.io";
      galleries = [
        {
          name = "default";
          gallery_path = "gallery/";
        }
      ];
    };
  };

  services.monloader = {
    enable = true;
    package = pkgs.voids.monloader;
    settings = {
      server.base_url = "http://monloader.auri.dedyn.io";
    };
  };

  services.nginx.virtualHosts."monbooru.auri.dedyn.io" = {
    useACMEHost = "auri.dedyn.io";
    forceSSL = true;
    locations."/".proxyPass = "http://localhost:${toString config.services.monbooru.port}/";
  };

  services.nginx.virtualHosts."monloader.auri.dedyn.io" = {
    useACMEHost = "auri.dedyn.io";
    forceSSL = true;
    locations."/".proxyPass = "http://localhost:${toString config.services.monloader.port}/";
  };
}
