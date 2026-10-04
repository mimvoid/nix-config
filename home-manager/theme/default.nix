{ pkgs, config, ... }:

{
  imports = [
    ./fonts.nix
    ./hellwal.nix
    ./xresources.nix
  ];

  gtk = {
    enable = true;
    inherit (pkgs.theme.gtk) theme;
    gtk4.theme = config.gtk.theme;

    font = pkgs.theme.fonts.sansSerif;
    iconTheme = pkgs.theme.icons;
    cursorTheme = pkgs.theme.cursor;
  };

  qt = {
    enable = true;
    platformTheme.name = "gtk3";
    style.name = "breeze";
  };

  home.pointerCursor = {
    enable = true;
    inherit (pkgs.theme.cursor) name size package;
    gtk.enable = true;
    hyprcursor.enable = true;
    x11.enable = true;
  };
}
