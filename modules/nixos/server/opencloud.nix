{ config, pkgs, ... }:

{
  services.opencloud = {
    enable = true;
    package = pkgs.opencloud;
    url = "https://opencloud.auri.dedyn.io";
    environment.PROXY_TLS = "false"; # disable https when behind reverse proxy
  };

  services.nginx.virtualHosts."opencloud.auri.dedyn.io" = {
    useACMEHost = "auri.dedyn.io";
    forceSSL = true;
    locations."/" = {
      proxyPass = "http://127.0.0.1:${toString config.services.opencloud.port}";
      proxyWebsockets = true;
      recommendedProxySettings = true;
    };
  };

  # CalDAV and CardDAV, taken from https://wiki.nixos.org/wiki/OpenCloud
  services.opencloud.settings.proxy.additional_policies = [
    {
      name = "default";
      routes =
        let
          radicaleRoute = kind: endpoint: {
            inherit endpoint;
            backend = "http://127.0.0.1:5232";
            remote_user_header = "X-Remote-User";
            skip_x_access_token = true;
            additional_headers = [ { "X-Script-Name" = "/" + kind; } ];
          };
        in
        [
          (radicaleRoute "caldav" "/caldav/")
          (radicaleRoute "caldav" "/.well-known/caldav")
          (radicaleRoute "carddav" "/carddav/")
          (radicaleRoute "carddav" "/.well-known/carddav")
        ];
    }
  ];

  services.radicale = {
    enable = true;
    settings = {
      server = {
        hosts = [ "127.0.0.1:5232" ];
        ssl = false; # disable SSL when behind reverse proxy
      };
      auth.type = "http_x_remote_user"; # disable authentication, use the username OpenCloud provides
      web.type = "none";
      storage = {
        filesystem_folder = "/var/lib/radicale/collections";
        predefined_collections = builtins.toJSON {
          appointments = {
            "C:supported-calendar-component-set" = "VEVENT,VJOURNAL,VTODO";
            "D:displayname" = "Appointments";
            tag = "VCALENDAR";
            "ICAL:calendar-color" = "#C23E73FF";
          };
          tasks = {
            "C:supported-calendar-component-set" = "VTODO";
            "D:displayname" = "Tasks";
            tag = "VCALENDAR";
            "ICAL:calendar-color" = "#B16002FF";
          };
          contacts = {
            "D:displayname" = "Contacts";
            tag = "VADDRESSBOOK";
          };
        };
      };
    };
  };
}
