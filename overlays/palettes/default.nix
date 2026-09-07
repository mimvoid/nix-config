/**
  A set of palettes in various formats.

  Usage examples:
  pkgs.palettes.<name>.hexNoHashtag.<color-name>
  pkgs.palettes.<name>.rgbDec.<color-name>.r
*/
{ pkgs }:
let
  paletteLib = import ./lib.nix { inherit (pkgs) lib; };

  transform =
    hex:
    let
      inherit (paletteLib) mapValuesRec mapRgbSplitRec;
      rgbSplit = mapValuesRec paletteLib.hexToRgb hex;
    in
    {
      inherit hex rgbSplit;
      hexNoHashtag = mapValuesRec paletteLib.noHashtag hex;
      hexRgbWrap = mapValuesRec paletteLib.rgbWrapHex hex;
      rgb = mapRgbSplitRec paletteLib.joinRgb rgbSplit;
      rgba = mapRgbSplitRec paletteLib.joinRgba rgbSplit;
    };

  transformFile = file: transform (import file);
in
{
  lib = paletteLib;
  moonfall-eve = transformFile ./moonfall/eve.nix;
  macchi-nightlight = transformFile ./catppuccin/macchi-nightlight.nix;
  catppuccin-macchiato = transformFile ./catppuccin/macchiato.nix;
}
