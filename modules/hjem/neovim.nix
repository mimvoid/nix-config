{ pkgs, inputs, ... }:

{
  packages = [
    inputs.nvim.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  # Make default editor
  environment.sessionVariables.EDITOR = "nvim";
}
