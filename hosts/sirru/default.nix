{ inputs, ... }:

{
  imports = builtins.attrValues {
    hardware = ./hardware-configuration.nix;
    zinnia = ./zinnia.nix;
    inherit (inputs.self.nixosModules)
      boot
      console
      core
      desktop
      docker
      gamemode
      greetd
      hyprland
      intel
      nixConfig
      power
      printing
      tailscale
      thunar
      virt
      xdgPortal
      zsh
      ;
  };

  networking.hostName = "sirru";

  services.libinput.enable = true; # Touchpad support.
  programs.nix-ld.enable = true; # Enable binaries.
}
