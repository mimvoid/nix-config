{ pkgs, lib, config, ... }:

{
  # Let greetd unlock gnome keyring
  security.pam.services = {
    login.enableGnomeKeyring = true;
    greetd.enableGnomeKeyring = true;
  };

  services.greetd = {
    enable = true;
    settings.default_session = {
      command =
        let
          sessions =
            [ ]
            ++ lib.optionals config.programs.hyprland.enable [
              "${config.programs.hyprland.package}/share/wayland-sessions"
            ];

          theme = builtins.concatStringsSep ";" [
            "border=blue"
            "container=black"
            "text=white"
            "time=yellow"
            "prompt=magenta"
            "input=gray"
            "action=blue"
            "button=yellow"
          ];
        in
        builtins.concatStringsSep " " [
          (lib.getExe pkgs.tuigreet)
          "--greeting 'Welcome back!'"
          "--time --time-format '%a, %b %d %Y - %H:%M'"
          "--asterisks"
          "--window-padding 2 --container-padding 2"
          "--remember --remember-session"
          "--sessions ${builtins.concatStringsSep ":" sessions}"
          "--theme '${theme}'"
        ];

      user = "greeter";
    };
  };

  # source: https://www.reddit.com/r/NixOS/comments/u0cdpi/tuigreet_with_xmonad_how
  systemd.services.greetd.serviceConfig = {
    Type = "idle";
    StandardInput = "tty";
    StandardOutput = "tty";
    StandardError = "journal";
    TTYReset = true;
    TTYVHangup = true;
    TTYVTDisallocate = true;
  };
}
