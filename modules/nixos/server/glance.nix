{ config, lib, ... }:
let
  inherit (lib.lists) singleton;
in
{
  imports = [ ./mcstatus-local.nix ];

  services.mcstatus-local.enable = true;

  services.glance = {
    enable = true;
    settings = {
      branding.hide-footer = true;
      pages = singleton {
        name = "Home";
        width = "slim";
        hide-desktop-navigation = true;
        center-vertically = true;
        columns = singleton {
          size = "full";
          widgets = [
            {
              type = "server-stats";
              servers = singleton {
                name = "Auriga";
                type = "local";
              };
            }
            {
              type = "monitor";
              title = "Services";
              cache = "1m";
              sites =
                [ ]
                ++ lib.optionals config.services.nextcloud.enable (singleton {
                  title = "Nextcloud";
                  url = "https://" + config.services.nextcloud.hostName;
                  icon = "si:nextcloud";
                })
                ++ lib.optionals config.services.immich.enable (singleton {
                  title = "Immich";
                  url = "https://immich.auri.dedyn.io";
                  icon = "si:immich";
                })
                ++ lib.optionals config.services.karakeep.enable (singleton {
                  title = "Karakeep";
                  url = "https://karakeep.auri.dedyn.io";
                  icon = "si:karakeep";
                })
                ++ lib.optionals config.services.paperless.enable (singleton {
                  title = "Paperless-ngx";
                  url = "https://" + config.services.paperless.domain;
                  icon = "si:paperlessngx";
                })
                ++ lib.optionals config.services.szurubooru.enable (singleton {
                  title = config.services.szurubooru.server.settings.name;
                  url = config.services.szurubooru.server.settings.domain;
                  icon = "mdi:tag-heart";
                });
            }
            {
              type = "custom-api";
              title = "Dappled Cherry";
              url = "http://${config.services.mcstatus-local.host}:${toString config.services.mcstatus-local.port}";
              cache = "30s";
              template = ''
                <div style="display:flex; align-items:center; gap:12px;">
                  <div style="border-radius:4px; overflow:hidden;">
                    {{ if .JSON.Exists "icon" }}
                    <img src="{{ .JSON.String "icon" | safeURL }}" width="48" height="48" style="object-fit:contain" />
                    {{ else }}
                    <svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 20 20" fill="currentColor" style="width:48px; height:48px; opacity:0.5;">
                      <path fill-rule="evenodd" d="M1 5.25A2.25 2.25 0 0 1 3.25 3h13.5A2.25 2.25 0 0 1 19 5.25v9.5A2.25 2.25 0 0 1 16.75 17H3.25A2.25 2.25 0 0 1 1 14.75v-9.5Zm1.5 5.81v3.69c0 .414.336.75.75.75h13.5a.75.75 0 0 0 .75-.75v-2.69l-2.22-2.219a.75.75 0 0 0-1.06 0l-1.91 1.909.47.47a.75.75 0 1 1-1.06 1.06L6.53 8.091a.75.75 0 0 0-1.06 0l-2.97 2.97ZM12 7a1 1 0 1 1-2 0 1 1 0 0 1 2 0Z" clip-rule="evenodd" />
                    </svg>
                    {{ end }}
                  </div>

                  <div>
                    <p class="size-h4 block text-truncate color-highlight">
                      {{ $online := .JSON.Bool "online" }}
                      <span style="
                        width: 8px; height: 8px; border-radius: 50%; display: inline-block;
                        background-color: var(--color-{{ if $online }}positive{{ else }}negative{{ end }});
                      "></span>
                      {{ if $online }}Online{{ else }}Offline{{ end }}
                    </p>

                    <ul class="list-horizontal-text">
                      {{ if .JSON.Exists "version" }}
                      <li>{{ .JSON.String "version" }}</li>
                      {{ end }}
                      <li>
                        {{- if .JSON.Exists "players" }}
                        {{ $sample := .JSON.Array "players.sample" }}
                        <span {{ if $sample }}data-popover-type="html"{{ end }}>
                          {{ if $sample }}
                          <div data-popover-html>
                            {{ range $sample }}<p>{{ .String "name" }}</p>{{ end }}
                          </div>
                          {{ end }}
                          {{ .JSON.Int "players.online" | formatNumber }}/{{ .JSON.Int "players.max" | formatNumber }} players
                        </span>
                        {{ else }}
                        0 players
                        {{ end }}
                      </li>
                    </ul>
                  </div>
                </div>
              '';
            }
          ];
        };
      };
    };
  };

  services.nginx.virtualHosts."auri.dedyn.io" = {
    useACMEHost = "auri.dedyn.io";
    forceSSL = true;
    locations."/".proxyPass =
      "http://127.0.0.1:${toString config.services.glance.settings.server.port}";
  };
}
