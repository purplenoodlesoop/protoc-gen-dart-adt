{ pkgs }:
pkgs.writeShellApplication {
  name = "fmt";
  text = ''
    set -euo pipefail
    cd "$(${pkgs.git}/bin/git rev-parse --show-toplevel)"
    ${pkgs.nixfmt}/bin/nixfmt flake.nix nix/*.nix
    ${pkgs.dart}/bin/dart format test/test test/bin
  '';
}
