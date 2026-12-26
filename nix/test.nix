{
  config,
  lib,
  pkgs,
  ...
}:
let
  generated =
    pkgs.runCommandLocal "shapes-generated"
      {
        nativeBuildInputs = [ pkgs.protobuf ];
      }
      ''
        mkdir -p "$out/adt" "$out/official"
        protoc -I ${../test/proto} shapes/v1/shapes.proto \
          --plugin=protoc-gen-dart=${lib.getExe config.flake.packages.protoc-gen-dart} \
          --dart_out="$out/adt"
        protoc -I ${../test/proto} shapes/v1/shapes.proto \
          --plugin=protoc-gen-dart=${lib.getExe pkgs.protoc-gen-dart} \
          --dart_out="$out/official"
      '';

  test = pkgs.buildDartApplication {
    pname = "protoc-gen-dart-adt-test";
    version = "0";
    src = ../test;
    pubspecLock = lib.importJSON ../test/pubspec.lock.json;
    postPatch = "cp -r ${generated} lib && chmod -R u+w lib";
    dontDartBuild = true;
    dontDartInstall = true;
    doCheck = true;

    checkPhase = ''
      runHook preCheck

      dart analyze --fatal-infos lib/adt test bin
      packageRun test --reporter expanded

      # What must not compile, and why it does not.
      grep -nE '// (non|undefined)_' rejects/rejects.dart \
        | sed -E 's/^([0-9]+):.*\/\/ (.*)$/\1 \2/' \
        | while read -r line codes; do for code in $codes; do echo "$line $code"; done; done \
        > expected
      [ -s expected ]
      dart analyze --format=machine rejects 2>&1 \
        | awk -F'|' 'NF > 5 { print $5, tolower($3) }' | sort -n > found || true
      diff <(sort -n expected) found

      # Flutter compiles releases with this stripper of unused fields. It goes by
      # the annotations of the accessors, and what it takes reads as empty.
      dart compile exe --extra-gen-kernel-options=--protobuf-tree-shaker-v2 \
        bin/stripped.dart -o stripped
      [ "$(./stripped GgF4)" = "label x" ]
      [ "$(./stripped OAI=)" = "side 2" ]

      runHook postCheck
    '';

    installPhase = ''
      for output in $(getAllOutputNames); do touch "''${!output}"; done
    '';
  };
in
{
  flake.output.checks = {
    inherit test;
    fmt-check = pkgs.runCommandLocal "fmt-check" { nativeBuildInputs = [ pkgs.nixfmt ]; } ''
      nixfmt --check ${../flake.nix} ${../nix}/*.nix
      touch $out
    '';
  };
}
