// Each marked line must be an error of the kind it names. Nothing else may be.
import 'package:shapes/adt/shapes/v1/shapes.pb.dart';

String missingCase(DrawingClone clone) => switch (clone) { // non_exhaustive_switch_expression
  DrawingCloneOne() => 'one',
  DrawingCloneNotSet() => 'none',
};

int missingValue(Side side) => switch (side) { // non_exhaustive_switch_expression
  Side.SIDE_LEFT => 1,
  Side.SIDE_RIGHT => 2,
};

Object otherCasesValue(DrawingClone clone) => switch (clone) {
  DrawingCloneOne(:final two) => two, // undefined_getter
  _ => 0,
};

Object looseValue(Drawing drawing) => drawing.label; // undefined_getter

Object looseCheck(Drawing drawing) => drawing.hasLabel(); // undefined_method

Object looseTag(Drawing drawing) => drawing.whichShape(); // undefined_method

Drawing twoAtOnce() => Drawing(circle: Circle(), label: 'x'); // undefined_named_parameter undefined_named_parameter
