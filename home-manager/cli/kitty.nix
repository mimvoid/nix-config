{ pkgs, ... }:

{
  programs.kitty = {
    enable = true;

    font = {
      inherit (pkgs.theme.fonts.monospace) name package;
      size = pkgs.theme.fonts.terminal-size-float;
    };

    settings =
      let
        inherit (pkgs.palettes.moonfall-eve) hex;
      in
      {
        foreground = hex.base06;
        background = hex.base00;
        selection_background = hex.base0F;

        # black
        color0 = hex.base01;
        color8 = hex.base02;

        color1 = hex.red;
        color2 = hex.green;
        color3 = hex.yellow;
        color4 = hex.blue;
        color5 = hex.magenta;
        color6 = hex.cyan;

        color9 = hex.red;
        color10 = hex.green;
        color11 = hex.yellow;
        color12 = hex.blue;
        color13 = hex.magenta;
        color14 = hex.cyan;

        # white
        color7 = hex.base03;
        color15 = hex.base04;

        active_border_color = hex.yellow;
        inactive_border_color = hex.base03;
        url_color = hex.green;

        cursor = "none"; # colored with the text underneath
        cursor_text_color = "background"; # fg colored with terminal background
        selection_foreground = "none";

        active_tab_foreground = hex.base00;
        active_tab_background = hex.yellow;
        inactive_tab_foreground = hex.base06;
        inactive_tab_background = hex.base00;
      };

    extraConfig = ''
      remember_window_size no
      background_opacity 0.9
      modify_font cell_height -8px
      modify_font baseline 2

      # Windows
      inactive_text_alpha 0.75
      focus_follows_mouse yes

      # Tabs
      tab_bar_style separator
      tab_separator ""
      tab_title_template " {fmt.fg.tab}{bell_symbol}{activity_symbol}{title} "
      tab_title_max_length 12
      tab_bar_align right
      active_tab_font_style bold

      # Cursor
      disable_ligatures cursor
      cursor_shape block
      cursor_shape_unfocused hollow
      cursor_blink_interval 0

      # Misc
      allow_remote_control yes
      scrollback_lines 2048
      strip_trailing_spaces smart
      enable_audio_bell no
      confirm_os_window_close 0

      window_margin_width 0
      window_padding_width 0 14
      scrollbar_handle_opacity 0.5
      mouse_hide_wait -1

      # Keybindings
      map ctrl+alt+enter launch --cwd=current
      # override to open in the same directory
      map --allow-fallback=shifted,ascii ctrl+shift+t new_tab_with_cwd

      include ~/.cache/hellwal/kitty-colors.conf
    '';
  };
}
