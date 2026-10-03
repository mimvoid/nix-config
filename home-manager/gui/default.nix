{ pkgs, ... }:

{
  imports = [
    ./thunar.nix
    ./zathura.nix
  ];

  home.packages = builtins.attrValues {
    inherit (pkgs) nextcloud-client tauon;
    inherit (pkgs.unstable) obsidian zotero;
    prismlauncher = pkgs.prismlauncher.override {
      jdks = [ pkgs.jdk21 pkgs.jdk25 ];
    };
  };

  services.nextcloud-client = {
    enable = true;
    startInBackground = true;
  };

  services.syncthing = {
    enable = true;
    tray = {
      enable = true;
      package = pkgs.syncthingtray-minimal;
      command = "syncthingtray --wait";
    };
  };
}
