{ pkgs, lib, ... }:

{
  packages = builtins.attrValues {
    inherit (pkgs) less;
    bat = pkgs.symlinkJoin {
      name = "bat";
      paths = [ pkgs.bat ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/bat --add-flags "--theme=ansi"
      '';
    };
  };

  environment.sessionVariables = {
    PAGER = "less";
    LESS = builtins.concatStringsSep " " [
      "--ignore-case"
      "--status-column"
      "--use-color"
      "--quit-if-one-screen"
      "--no-init"
      "--window=-4"
      "--HILITE-UNREAD"
      "--RAW-CONTROL-CHARS" # highlighting with lesspipe
    ];
    LESSOPEN = "|${lib.getExe pkgs.lesspipe} %s";
    BAT_STYLE = "numbers,changes";
    MANPAGER = "nvim +Man!";
  };
}
