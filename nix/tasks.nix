{ pkgs, ... }:
{
  tasks.fmt = {
    description = "Format the Nix and the tests' Dart";
    body = ''
      set -euo pipefail
      cd "$(${pkgs.git}/bin/git rev-parse --show-toplevel)"
      ${pkgs.nixfmt}/bin/nixfmt flake.nix nix/*.nix
      ${pkgs.dart}/bin/dart format test/test test/bin
    '';
  };
}
