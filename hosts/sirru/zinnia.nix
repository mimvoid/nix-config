{
  inputs,
  pkgs,
  config,
  lib,
  ...
}:

{
  imports = [
    inputs.hjem.nixosModules.default
    inputs.self.nixosModules.zsh
  ];

  users.users.zinnia = {
    isNormalUser = true;
    description = "zinnia";

    extraGroups = [
      "wheel"
      "networkmanager"
    ]
    ++ lib.optionals config.virtualisation.podman.enable [ "podman" ]
    ++ lib.optionals config.virtualisation.libvirtd.enable [ "libvirtd" ];

    shell = pkgs.zsh;
  };

  nix.settings.trusted-users = lib.mkAfter [ "zinnia" ];

  hjem = {
    linker = null;
    specialArgs = { inherit inputs; };
    clobberByDefault = true;
    extraModules = builtins.attrValues {
      inherit (inputs.self.hjemModules)
        directories
        git
        neovim
        pagers
        shells
        ;
    };

    users.zinnia = {
      enable = true;
      packages = [ pkgs.oh-my-posh ];
    };
  };
}
