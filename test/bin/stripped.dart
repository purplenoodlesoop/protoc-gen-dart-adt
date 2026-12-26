import 'dart:convert';

import 'package:shapes/adt/shapes/v1/shapes.pb.dart';

/// Reads a drawing the way an app does, in a program compiled as Flutter
/// compiles a release: fields that no code names are stripped from it.
void main(List<String> arguments) {
  final drawing = Drawing.fromBuffer(base64Decode(arguments.single));
  print(switch (drawing.shape) {
    DrawingShape_Label(:final label) => 'label $label',
    DrawingShape_Side(:final side) => 'side ${side.value}',
    DrawingShape_NotSet_() => 'nothing',
    _ => 'another',
  });
}
