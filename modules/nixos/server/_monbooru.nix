{
  config,
  pkgs,
  lib,
  ...
}:

let
  cfg = config.services.monbooru;
  inherit (lib)
    mkOption
    mkEnableOption
    mkIf
    mkPackageOption
    types
    ;
  format = pkgs.formats.toml { };
in

{
  options = {
    services.monbooru = {
      enable = mkEnableOption "Monbooru, a self-hosted, booru-style gallery for a personal image collection";

      package = mkPackageOption pkgs [ "monbooru" ] { };

      host = lib.mkOption {
        type = types.str;
        default = "127.0.0.1";
        example = "0.0.0.0";
        description = "The host address for Monbooru to bind to.";
      };

      port = mkOption {
        type = types.port;
        default = 8455;
        example = 9000;
        description = "Port to expose HTTP service.";
      };

      dataDir = mkOption {
        type = types.path;
        default = "/var/lib/monbooru";
        example = "/var/lib/booru";
        description = ''
          The path to the data directory in which Monbooru will store its data.
        '';
      };

      user = mkOption {
        type = types.str;
        default = "monbooru";
        description = ''
          User account under which Monbooru runs.
        '';
      };

      group = mkOption {
        type = types.str;
        default = "monbooru";
        description = ''
          Group under which Monbooru runs.
        '';
      };

      settings = mkOption {
        type = types.submodule {
          freeformType = format.type;
          options = {
            galleries =
              let
                galleryType = types.submodule {
                  options = {
                    name = mkOption {
                      type = types.str;
                      description = "The name of the gallery.";
                    };
                    gallery_path = mkOption {
                      type = types.str;
                      description = "The folder holding the gallery's images.";
                    };
                  };
                };
              in
              lib.mkOption {
                type = types.listOf galleryType;
                default = [
                  {
                    name = "default";
                    gallery_path = "${cfg.dataDir}/gallery";
                  }
                ];
              };

            server = lib.mkOption {
              type = types.submodule {
                freeformType = format.type;
                options = {
                  base_url = lib.mkOption {
                    type = types.str;
                    default = "http://localhost:${toString cfg.port}";
                    example = "http://monbooru.example.com";
                    description = "The host address for Monbooru to bind to.";
                  };
                };
              };
            };

            paths = lib.mkOption {
              type = types.submodule {
                options = {
                  data_path = lib.mkOption {
                    type = types.str;
                    default = "${cfg.dataDir}/data";
                  };
                  model_path = lib.mkOption {
                    type = types.str;
                    default = "${cfg.dataDir}/models";
                  };
                };
              };
            };
          };
        };
        description = ''
          Configuration to write to {file}`monbooru.toml`.
          See <https://monbooru.github.io/mondocs/advanced/configuration.html> for more information.
        '';
      };
    };
  };

  config = mkIf cfg.enable {
    users.groups = mkIf (cfg.group == "monbooru") {
      monbooru = { };
    };

    users.users = mkIf (cfg.user == "monbooru") {
      monbooru = {
        group = cfg.group;
        home = cfg.dataDir;
        isSystemUser = true;
        createHome = true;
        description = "Monbooru Daemon user";
      };
    };

    systemd.services.monbooru =
      let
        configFile = format.generate "monbooru.toml" (
          lib.pipe cfg.settings [
            (lib.filterAttrsRecursive (_: x: x != null))
          ]
        );
      in
      {
        description = "Server of Monbooru, a self-hosted, booru-style gallery for a personal image collection";

        wantedBy = [ "multi-user.target" ];
        after = [ "network.target" ];

        path = [ pkgs.ffmpeg-headless ];

        environment = {
          MONBOORU_SERVER_BIND_ADDRESS = "${cfg.host}:${toString cfg.port}";
        };

        script = ''
          touch ${cfg.dataDir}/monbooru.toml
          chmod 0640 ${cfg.dataDir}/monbooru.toml
          ${lib.getExe pkgs.envsubst} -i ${configFile} -o ${cfg.dataDir}/monbooru.toml

          ${lib.getExe cfg.package} -no-browser
        '';

        serviceConfig = {
          User = cfg.user;
          Group = cfg.group;

          Type = "simple";
          Restart = "on-failure";

          StateDirectory = mkIf (cfg.dataDir == "/var/lib/monbooru") "monbooru";
          WorkingDirectory = cfg.dataDir;

          NoNewPrivileges = true;
          ProtectSystem = "strict";
          ProtectHome = true;
          PrivateTmp = true;
        };
      };
  };

  meta = {
    maintainers = with lib.maintainers; [ mimvoid ];
  };
}
