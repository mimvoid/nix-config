{ pkgs, lib, ... }:

{
  systemd.user.services.mega-cmd-server = {
    Install = {
      WantedBy = [ "graphical-session.target" ];
    };

    Unit = {
      Description = "mega-cmd-server";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };

    Service = {
      ExecStart = lib.getExe' pkgs.megacmd "mega-cmd-server";
      Environment = [
        "PATH=$PATH:${lib.makeBinPath [ pkgs.megacmd ]}"
      ];
      Restart = "always";
      RestartSec = 10;
    };
  };
}
