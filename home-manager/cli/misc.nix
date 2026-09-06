{ pkgs, ... }:

{
  home.packages = builtins.attrValues {
    inherit (pkgs)
      gnumake

      # media
      imagemagick
      exiftool
      mediainfo
      nsxiv

      # other
      megacmd
      tlrc
      libnotify
      dwt1-shell-color-scripts

      navi
      eza
      ;
    inherit (pkgs.voids) mdopen;
    inherit (pkgs.unstable) fzf zoxide;
  };

  home.sessionVariables.FZF_DEFAULT_OPTS = builtins.concatStringsSep " " [
    "--height=60%"
    "--layout=reverse"
    "--cycle"
    "--no-scrollbar"
    "--no-bold"
    "--color=16"

    "--bind 'alt-k:up'"
    "--bind 'alt-j:down'"
    "--bind 'ctrl-y:execute-silent(printf {} | cut -f 2- | wl-copy --trim-newline)'"
  ];

  programs.aria2 = {
    enable = true;
    settings = {
      file-allocation = "none";
      seed-time = 0;
    };
  };
}
