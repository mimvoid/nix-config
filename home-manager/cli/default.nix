{ pkgs, ... }:

{
  imports = [
    ./dooit
    ./yazi
    ./kitty.nix
    ./misc.nix
  ];

  home.packages = [
    pkgs.voids.arttime
    pkgs.fletchling
    pkgs.voids.fontpreview
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
}
