{ config, ... }:

{
  services.paperless = {
    enable = true;
    configureNginx = true;
    domain = "paperless.auri.dedyn.io";
    passwordFile = config.sops.secrets."paperless_ngx/admin_pass".path;
    settings = {
      PAPERLESS_ADMIN_USER = "adda";
      PAPERLESS_FILENAME_FORMAT = "{{ created_year }}/{{ title }}";
    };
  };
  services.nginx.virtualHosts.${config.services.paperless.domain}.useACMEHost = "auri.dedyn.io";

  sops.secrets."paperless_ngx/admin_pass" = { };
}
