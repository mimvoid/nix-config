{ lib }:

rec {
  /**
    Remove the leading "#" from a string, if it exists.

    # Type

    noHashtag :: string -> string

    # Examples

    noHashtag "#ffffff"
    => "ffffff"

    noHashtag "000000"
    => "000000"
  */
  noHashtag = lib.strings.removePrefix "#";

  /**
    Surround a hex string with "rgb()" or "rgba()".
    Useful for config formats like Hyprlang.

    # Type

    rgbWrapHex :: string -> string

    # Examples

    rgbWrapHex "#ffffff"
    => "rgb(ffffff)"

    rgbWrapHex "#f02bab33"
    => "rgba(f02bab33)"
  */
  rgbWrapHex =
    s:
    let
      hex = noHashtag s;
    in
    if builtins.stringLength hex == 8 then "rgba(${hex})" else "rgb(${hex})";

  /**
    Convert a hex RGB string to an attrset of red, green, blue, and alpha values.

    # Type

    hexToRgb :: string -> attrset

    # Examples

    hexToRgb "ffffff"
    => { a = 255; b = 255; g = 255; r = 255; };

    hexToRgb "#ffffffcc"
    => { a = 204; b = 255; g = 255; r = 255; };
  */
  hexToRgb =
    s:
    let
      hex = noHashtag s;
      len = builtins.stringLength hex;
      numChars = if len == 3 then 1 else 2;

      # Takes the starting index of the substring
      fromHex = startIndex: lib.trivial.fromHexString (builtins.substring startIndex numChars hex);
    in
    {
      r = fromHex 0;
      g = fromHex numChars;
      b = fromHex (numChars * 2);

      # Get the alpha value if it exists, defaults to 255
      a = if len == 8 then (fromHex 6) else 255;
    };

  /**
    Join an attribute set of RGB values into an string of RGB values.
    Ignores any alpha value.

    # Type

    joinRgb :: attrset -> string

    # Examples

    joinRgb { a = 204; b = 255; g = 250; r = 245; };
    => "245,250,255"
  */
  joinRgbValues = attrs: "${toString attrs.r},${toString attrs.g},${toString attrs.b}";

  /**
    Join an attribute set of RGB values into an RGB string.
    Ignores any alpha value.

    # Type

    joinRgb :: attrset -> string

    # Examples

    joinRgb { a = 204; b = 255; g = 250; r = 245; };
    => "rgb(245,250,255)"
  */
  joinRgb = attrs: "rgb(${joinRgbValues attrs})";

  /**
    Join an attribute set of RGB values into an RGBA string. Defaults to 255 for the alpha value.

    # Type

    joinRgba :: attrset -> string

    # Examples

    joinRgb { a = 204; b = 255; g = 250; r = 245; };
    => "rgb(245,250,255,204)"
  */
  joinRgba = attrs: "rgba(${joinRgbValues attrs},${if attrs ? a then toString attrs.a else "255"})";

  isSplitRgb = set: builtins.isAttrs set && set ? r && set ? g && set ? b;
  isSplitRgba = set: isSplitRgb set && set ? a;

  /**
    Maps an attribute set recursively, but the mapping function only takes in a value.

    # Type
    mapValuesRec :: (a -> b) -> { [String] :: a } -> [b]
  */
  mapValuesRec = fun: lib.attrsets.mapAttrsRecursive (_name: value: fun value);

  /**
    Maps an attribute set recusively, but the mapping function only takes in a value,
    and only recurses if the value is not a split RGB attribute set.

    # Type
    mapRgbSplitRec = (a -> b) -> attrset -> attrset
  */
  mapRgbSplitRec =
    fun: lib.attrsets.mapAttrsRecursiveCond (attrs: !(isSplitRgb attrs)) (_name: value: fun value);
}
