{
  config,
  pkgs,
  lib,
  ...
}:

let
  cfg = config.services.monloader;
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
  imports = [ ./_monbooru.nix ];

  options = {
    services.monloader = {
      enable = mkEnableOption "Monloader, an online media downloader for monbooru";

      package = mkPackageOption pkgs [ "monloader" ] { };

      host = lib.mkOption {
        type = types.str;
        default = "127.0.0.1";
        example = "0.0.0.0";
        description = "The host address for Monloader to bind to.";
      };

      port = mkOption {
        type = types.port;
        default = 8456;
        example = 9001;
        description = "Port to expose HTTP service.";
      };

      dataDir = mkOption {
        type = types.path;
        default = "/var/lib/monloader";
        example = "/var/lib/mon";
        description = ''
          The path to the data directory in which Monloader will store its data.
        '';
      };

      user = mkOption {
        type = types.str;
        default = "monloader";
        description = ''
          User account under which Monbooru runs.
        '';
      };

      group = mkOption {
        type = types.str;
        default = "monloader";
        description = ''
          Group under which Monbooru runs.
        '';
      };

      gallerydl = lib.mkOption {
        type = types.submodule {
          options = {
            package = mkPackageOption pkgs [ "gallery-dl" ] { };
          };
        };
      };

      settings = mkOption {
        type = types.submodule {
          freeformType = format.type;
          options = {
            server = lib.mkOption {
              type = types.submodule {
                freeformType = format.type;
                options = {
                  base_url = lib.mkOption {
                    type = types.str;
                    default = "http://localhost:${toString cfg.port}";
                    example = "http://monloader.example.com";
                    description = "The host address for Monloader to bind to.";
                  };
                };
              };
            };

            monbooru = lib.mkOption {
              type = types.submodule {
                freeformType = format.type;
                options = {
                  api_url = lib.mkOption {
                    type = types.str;
                    default = "http://localhost:${toString config.services.monbooru.port}";
                    example = "http://monbooru:8455";
                    description = "Where monloader reachs monbooru.";
                  };
                };
              };
            };

            gallerydl = lib.mkOption {
              type = types.submodule {
                freeformType = format.type;
                options = {
                  binary_path = lib.mkOption {
                    type = types.str;
                    default = lib.getExe cfg.gallerydl.package;
                  };
                  config_path = lib.mkOption {
                    type = types.str;
                    default = "${cfg.dataDir}/config/gallery-dl.json";
                  };
                  archive_path = lib.mkOption {
                    type = types.str;
                    default = "${cfg.dataDir}/config/gallery-dl-archive.sqlite";
                  };
                  cookies_dir = lib.mkOption {
                    type = types.str;
                    default = "${cfg.dataDir}/config/cookies";
                  };
                };
              };
            };
          };
        };
        description = ''
          Configuration to write to {file}`monloader.toml`.
          See <https://monbooru.github.io/mondocs/addons/monloader/configuration.html> for more information.
        '';
      };
    };
  };

  config = mkIf cfg.enable {
    users.groups = mkIf (cfg.group == "monloader") {
      monloader = { };
    };

    users.users = mkIf (cfg.user == "monloader") {
      monloader = {
        group = cfg.group;
        home = cfg.dataDir;
        isSystemUser = true;
        createHome = true;
        description = "Monloader Daemon user";
      };
    };

    systemd.services.monloader =
      let
        configFile = format.generate "monloader.toml" (
          lib.pipe cfg.settings [
            (lib.filterAttrsRecursive (_: x: x != null))
          ]
        );
      in
      {
        description = "Server of Monloader";

        wantedBy = [ "multi-user.target" ];
        after = [
          "network.target"
          "network-online.target"
        ];
        wants = [ "network-online.target" ];

        environment = {
          MONLOADER_SERVER_BIND_ADDRESS = "${cfg.host}:${toString cfg.port}";
        };

        script = ''
          touch ${cfg.dataDir}/monloader.toml
          chmod 0640 ${cfg.dataDir}/monloader.toml
          ${lib.getExe pkgs.envsubst} -i ${configFile} -o ${cfg.dataDir}/monloader.toml

          ${lib.getExe cfg.package} -no-browser
        '';

        serviceConfig = {
          User = cfg.user;
          Group = cfg.group;

          Type = "simple";
          Restart = "on-failure";

          StateDirectory = mkIf (cfg.dataDir == "/var/lib/monloader") "monloader";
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
