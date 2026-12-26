{
  description = "protoc-gen-dart with oneofs as sealed classes and enums as Dart enums";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    core-flake = {
      url = "github:purplenoodlesoop/core-flake/3e5c912f41d931113b1e507e54f2029582bdcd0c";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { core-flake, ... }:
    core-flake.lib.evalFlake {
      perSystem.imports = with core-flake.nixosModules; [
        tasks
        ci
        ./nix/generator.nix
        ./nix/test.nix
        ./nix/tasks.nix
      ];
    };
}
