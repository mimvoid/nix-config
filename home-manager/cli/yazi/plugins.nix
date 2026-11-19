{ pkgs, ... }:

{
  programs.yazi = {
    keymap.mgr.prepend_keymap = [
      # Smart paste plugin
      {
        on = "p";
        run = "plugin smart-paste";
      }
      # Max preview
      {
        on = "T";
        run = "plugin toggle-pane max-preview";
      }
    ];

    initLua = /* lua */ ''
      require("git"):setup()
      require("full-border"):setup()
    '';
  };

  xdg.configFile = pkgs.voids.lib.prependAttrs "yazi/plugins/" {
    "git.yazi".source = pkgs.yaziPlugins.git;
    "full-border.yazi".source = pkgs.yaziPlugins.full-border;
    "smart-paste.yazi".source = pkgs.yaziPlugins.smart-paste;
    "toggle-pane.yazi".source = pkgs.yaziPlugins.toggle-pane;
  };
}
