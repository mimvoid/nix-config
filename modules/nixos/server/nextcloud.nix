{ pkgs, config, ... }:

{
  services.nextcloud = {
    enable = true;
    package = pkgs.nextcloud35;

    hostName = "nextcloud.auri.dedyn.io";
    https = true;
    database.createLocally = true;
    configureRedis = true;
    config.dbtype = "mysql";

    phpOptions = {
      "opcache.interned_strings_buffer" = "32";
      "opcache.revalidate_feq" = "60";
      "opcache.jit" = "1255"; # enable JIT compiler in tracing mode
    };
    settings = {
      maintenance_window_start = 1;
      default_phone_region = "US";
      trusted_proxies = [ "127.0.0.1" ];
      log_type = "systemd";
      serverid = 0;

      preview_max_x = 2048;
      preview_max_y = 2048;
      preview_max_scale_factor = 1;
      enabledPreviewProviders = [
        "OC\\Preview\\GIF"
        "OC\\Preview\\JPEG"
        "OC\\Preview\\Krita"
        "OC\\Preview\\MarkDown"
        "OC\\Preview\\OpenDocument"
        "OC\\Preview\\PNG"
        "OC\\Preview\\TXT"
        "OC\\Preview\\WebP"
        "OC\\Preview\\HEIC"
      ];
    };
  };

  services.nginx.virtualHosts.${config.services.nextcloud.hostName} = {
    useACMEHost = "auri.dedyn.io";
    forceSSL = true;
  };

  users.users.nextcloud.extraGroups = [ "user" ];
}
