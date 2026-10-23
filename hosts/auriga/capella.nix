{ pkgs, inputs, ... }:

{
  imports = [
    inputs.hjem.nixosModules.default
    inputs.self.nixosModules.sops
  ];

  users.users.capella = {
    isNormalUser = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "minecraft"
    ];
    shell = pkgs.zsh;
  };
  sops.age.keyFile = "/home/capella/.config/sops/age/keys.txt";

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
    users.capella.enable = true;
  };
}
