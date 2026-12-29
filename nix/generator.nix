{ pkgs }:
# A patch and not a fork: a new release of the official generator is taken by
# moving nixpkgs, and the build fails when the patch no longer fits.
pkgs.protoc-gen-dart.overrideAttrs (old: {
  pname = "protoc-gen-dart-adt";
  patches = (old.patches or [ ]) ++ [ ../adt.patch ];
})
