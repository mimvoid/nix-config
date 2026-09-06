{ lib }:
let
  isNixModule =
    filepath: type:
    type == "regular" && lib.strings.hasSuffix ".nix" filepath
    ||
      type == "directory"
      && (
        let
          children = builtins.readDir filepath;
        in
        builtins.any (name: isNixModule "${filepath}/${name}" children.${name}) (
          builtins.attrNames children
        )
      );

  # Create an attrset of Nix files and their content from a directory.
  importRec =
    dir:
    lib.attrsets.mapAttrs'
      (name: value: {
        name = lib.strings.removeSuffix ".nix" name;
        value = if value == "directory" then importRec "${dir}/${name}" else import "${dir}/${name}";
      })
      (lib.attrsets.filterAttrs (name: value: isNixModule "${dir}/${name}" value) (builtins.readDir dir));
in
{
  nixosModules = importRec ./nixos;
  homeModules = importRec ./home-manager;
  hjemModules = importRec ./hjem;
}
