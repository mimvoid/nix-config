{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.mcstatus-local;
in
{
  options.services.mcstatus-local = {
    enable = lib.options.mkEnableOption "mcstatus local";

    host = lib.mkOption {
      type = lib.types.str;
      default = "localhost";
    };

    port = lib.mkOption {
      type = lib.types.port;
      default = 9550;
    };

    minecraftServerHost = lib.mkOption {
      type = lib.types.str;
      default = "localhost";
    };

    minecraftServerPort = lib.mkOption {
      type = lib.types.port;
      default = 25565;
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.services.mcstatus = {
      description = "Minecraft Server Status API";
      after = [ "network.target" ];
      wantedBy = [ "multi-user.target" ];

      path = [ (pkgs.python3.withPackages (ps: [ ps.mcstatus ])) ];

      script = ''
        python3 -c '
import json
from http.server import BaseHTTPRequestHandler, HTTPServer
from mcstatus import JavaServer

class StatusHandler(BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path != "/":
            self.send_response(404)
            self.end_headers()
            return

        try:
            server = JavaServer("${cfg.minecraftServerHost}", ${toString cfg.minecraftServerPort})
            status = server.status()

            status_code = 200
            response_data = {
              "online": True,
              "players": {
                "online": status.players.online,
                "max": status.players.max,
                "sample": status.players.sample,
              },
              "version": status.version.name,
              "icon": status.icon,
            }
        except Exception as e:
            status_code = 502 # Bad Gateway
            response_data = { "online": False, "error": str(e) }

        json_bytes = json.dumps(response_data).encode("utf-8")

        self.send_response(status_code)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(json_bytes)))
        self.end_headers()

        self.wfile.write(json_bytes)

HTTPServer(("${cfg.host}", ${toString cfg.port}), StatusHandler).serve_forever()
        '
      '';
    };
  };
}
