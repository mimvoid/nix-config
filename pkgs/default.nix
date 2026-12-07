{ pkgs }:
let
  inherit (pkgs) callPackage;
in
{
  arttime = callPackage ./arttime { };
  fontpreview = callPackage ./fontpreview { };
  gpl-palettes = callPackage ./gpl-palettes {
    palettes = [
      "catppuccin-macchiato"
      "rose-pine-moon"
      "ayu-mirage"
    ];
  };
  mdopen = callPackage ./mdopen { };

  monbooru = callPackage ./monbooru { };
  monloader = callPackage ./monloader { };

  zsh-help = callPackage ./zsh-help { };

  fonts = import ./fonts { inherit pkgs; };
  krita = import ./krita { inherit pkgs; };
}
