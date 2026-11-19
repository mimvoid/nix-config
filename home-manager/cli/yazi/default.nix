{
  imports = [ ./plugins.nix ];

  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    shellWrapperName = "yy";

    settings = {
      mgr = {
        ratio = [ 1 4 3 ];
        show_hidden = true;
        show_symlink = true;
        sort_by = "natural";
        sort_sensitive = false;
        sort_reverse = false;
        sort_dir_first = true;
        sort_translit = true;
        linemode = "none";
      };
      preview = {
        tab_size = 2;
        max_width = 2000;
        max_height = 2000;
      };
    };

    theme = {
      indicator.padding = { open = "▐"; close = "▌"; };
      mode = {
        normal_main = { fg = "black"; bg = "blue"; bold = true; };
        normal_alt = { fg = "blue"; bg = "darkgray"; };

        select_main = { fg = "black"; bg = "cyan"; bold = true; };
        select_alt = { fg = "cyan"; bg = "darkgray"; };

        unset_main = { fg = "black"; bg = "lightmagenta"; bold = true; };
        unset_alt = { fg = "lightmagenta"; bg = "darkgray"; };
      };
      status = {
        sep_left = { open = ""; close = ""; };
        sep_right = { open = ""; close = ""; };
        perm_sep = { fg = "gray"; };
        perm_type = { fg = "blue"; };
        perm_read = { fg = "yellow"; };
        perm_write = { fg = "red"; };
        perm_exec = { fg = "green"; };
      };
    };
  };
}
