# protoc-gen-dart-adt

The official [`protoc-gen-dart`](https://pub.dev/packages/protoc_plugin) with a
patch: a `oneof` becomes an algebraic data type, and an `enum` becomes a Dart
enum. The bytes, the JSON and the runtime (`package:protobuf`) stay the same.

```proto
message Event {
  uint64 sequence = 1;
  oneof kind {
    Status status = 2;
    Notify notify = 3;
  }
}
```

```dart
switch (event.kind) {
  case EventKindNotify(:final notify): show(notify);
  case EventKindStatus(:final status): keep(status);
  case EventKindNotSet(): break;
}

Event(kind: .notify(Notify(title: 'done')));
```

## What changes

| | official | here |
|---|---|---|
| Which case it is | `event.whichKind()` | `event.kind`, a sealed class |
| Its value | `event.notify`, empty in any other case | only inside its case |
| Whether it is one case | `event.hasNotify()` | `event.kind is EventKindNotify` |
| Making one | `Event(notify: a, status: b)` compiles | `Event(kind: .notify(a))` |
| Setting it | `event.notify = a` | `event.kind = .notify(a)` |
| A switch over an enum | needs a `_` arm | covers every value, or doesn't compile |

The names of messages, plain fields and enum values stay as they were.

## What stays open

A client that is older than its server can be sent a case it doesn't know. That
case is `EventKindNotSet`, and the message still carries it when it is sent on.
An unknown value of an enum is its first value, as in the official code.

## Use

```nix
inputs.protoc-gen-dart-adt.url = "github:purplenoodlesoop/protoc-gen-dart-adt";
```

```sh
protoc --plugin=protoc-gen-dart=${protoc-gen-dart-adt}/bin/protoc-gen-dart \
  --dart_out=grpc:$out ...
```

It needs `package:protobuf` 6.1 and Dart 3.3 or newer. The short form `.notify(a)`
is Dart 3.10's; before that it is `EventKind.notify(a)`.

## How it is kept up

`adt.patch` is applied to the generator that nixpkgs builds, so a new version
comes with `nix flake update`, and the build fails if the patch no longer fits.
`nix flake check` compares what the generated code writes with what the official
one does, in both directions, lists what must not compile (`test/rejects`), and
runs a program compiled the way Flutter compiles releases, which strips fields
that look unused.

## License

BSD 3-Clause, as the generator it changes.
