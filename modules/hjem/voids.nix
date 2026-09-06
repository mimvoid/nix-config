{ config, lib, ... }:

{
  options.voids = {
    flakeDir = lib.mkOption {
      description = "Impure absolute path to the Nix flake";
      type = lib.types.str;
    };

    lib = lib.mkOption {
      description = "Utility functions";
      readOnly = true;
    };
  };

  config = {
    environment.sessionVariables.NH_FLAKE = config.voids.flakeDir;
    voids.lib = {
      symlink = pathStr: {
        source = "${config.voids.flakeDir}/${pathStr}";
      };
      symlinkHjem = pathStr: {
        source = "${config.voids.flakeDir}/modules/hjem/${pathStr}";
      };
    };
  };
}
