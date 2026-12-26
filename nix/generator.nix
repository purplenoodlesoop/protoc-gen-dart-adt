{ pkgs, ... }:
let
  # A patch and not a fork: a new release of the official generator is taken by
  # moving nixpkgs, and the build fails when the patch no longer fits.
  protoc-gen-dart = pkgs.protoc-gen-dart.overrideAttrs (old: {
    pname = "protoc-gen-dart-adt";
    patches = (old.patches or [ ]) ++ [ ../adt.patch ];
  });
in
{
  flake.packages = {
    inherit protoc-gen-dart;
    default = protoc-gen-dart;
  };
}
