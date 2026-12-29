{
  description = "protoc-gen-dart with oneofs as sealed classes and enums as Dart enums";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { nixpkgs, ... }:
    let
      each =
        outputs:
        nixpkgs.lib.genAttrs [
          "aarch64-darwin"
          "aarch64-linux"
          "x86_64-linux"
        ] (system: outputs nixpkgs.legacyPackages.${system});
      generator = pkgs: import ./nix/generator.nix { inherit pkgs; };
      fmt = pkgs: import ./nix/fmt.nix { inherit pkgs; };
    in
    {
      packages = each (pkgs: rec {
        protoc-gen-dart = generator pkgs;
        default = protoc-gen-dart;
      });

      checks = each (
        pkgs:
        import ./nix/test.nix {
          inherit pkgs;
          inherit (pkgs) lib;
          protoc-gen-dart = generator pkgs;
        }
      );

      apps = each (pkgs: {
        fmt = {
          type = "app";
          program = "${fmt pkgs}/bin/fmt";
          meta.description = "Format the Nix and the tests' Dart";
        };
      });

      devShells = each (pkgs: {
        default = pkgs.mkShell { packages = [ (fmt pkgs) ]; };
      });
    };
}
