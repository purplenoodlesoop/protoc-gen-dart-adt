import 'package:fixnum/fixnum.dart';
import 'package:shapes/adt/shapes/v1/shapes.pb.dart';
import 'package:shapes/official/shapes/v1/shapes.pb.dart' as official;
import 'package:test/test.dart';

/// Every case but `notSet`, with a value that isn't its type's default.
final everyShape = <DrawingShape_>[
  .circle(Circle(radius: 1.5)),
  .label('round'),
  .count(Int64.MAX_VALUE),
  .filled(true),
  .raw([1, 2, 255]),
  .side(Side.SIDE_RIGHT),
  .inner(Drawing(name: 'inside', shape: .filled(true))),
  .default_9('d'),
  .notSet_10('n'),
  .hashCode_11('h'),
];

/// No arm for "anything else": it stops compiling when a case is added.
String told(DrawingShape_ shape) => switch (shape) {
  DrawingShape_Circle(:final circle) => 'circle ${circle.radius}',
  DrawingShape_Label(:final label) => 'label $label',
  DrawingShape_Count(:final count) => 'count $count',
  DrawingShape_Filled(:final filled) => 'filled $filled',
  DrawingShape_Raw(:final raw) => 'raw ${raw.length}',
  DrawingShape_Side(:final side) => 'side ${where(side)}',
  DrawingShape_Inner(:final inner) => 'inner ${told(inner.shape)}',
  DrawingShape_Default() => 'default',
  DrawingShape_NotSet() => 'field not_set',
  DrawingShape_HashCode() => 'hash',
  DrawingShape_NotSet_() => 'nothing',
};

String where(Side side) => switch (side) {
  Side.SIDE_LEFT => 'left',
  Side.SIDE_RIGHT => 'right',
  Side.SIDE_UNSPECIFIED => 'nowhere',
};

void main() {
  test('every case goes through the wire as the official code writes it', () {
    for (final shape in everyShape) {
      final drawing = Drawing(
        name: 'n',
        shape: shape,
        clone_: const .two(7),
        anchor: Side.SIDE_LEFT,
        sparse: [Sparse.SPARSE_BELOW, Sparse.SPARSE_FAR],
        sides: [const MapEntry('a', Side.SIDE_RIGHT)],
        frame: Drawing_Frame(edge: const .known(Side.SIDE_PORT)),
      );
      final other = official.Drawing.fromBuffer(drawing.writeToBuffer());
      expect(other.writeToBuffer(), drawing.writeToBuffer());
      expect(other.writeToJson(), drawing.writeToJson());
      expect(other.toProto3Json(), drawing.toProto3Json());
      expect(other.unknownFields.isEmpty, isTrue);
      final back = Drawing.fromBuffer(other.writeToBuffer());
      expect(back, drawing);
      expect(told(back.shape), told(shape));
      expect(
        told((Drawing()..mergeFromProto3Json(other.toProto3Json())).shape),
        told(shape),
      );
    }
  });

  test('one case replaces another', () {
    final drawing = Drawing(shape: const .label('x'));
    for (final shape in everyShape) {
      drawing.shape = shape;
      expect(told(drawing.shape), told(shape));
      expect(
        drawing,
        Drawing(shape: shape),
        reason: 'nothing is left of the case before',
      );
    }
    drawing.shape = const .notSet();
    expect(drawing.shape, const DrawingShape_.notSet());
    expect(drawing.writeToBuffer(), isEmpty);
    drawing
      ..shape = const .filled(false)
      ..clearShape();
    expect(drawing, Drawing());
  });

  test('a default value is still a case', () {
    final drawing = Drawing(shape: const .filled(false));
    final back = Drawing.fromBuffer(drawing.writeToBuffer());
    expect(back.shape, const DrawingShape_.filled(false));
  });

  test('a case from a newer server is notSet, and is passed on', () {
    final sent = Drawing(name: 'n', shape: const .label('new'));
    final old = OldDrawing.fromBuffer(sent.writeToBuffer());
    expect(old.name, 'n');
    expect(old.shape, const OldDrawingShape.notSet());
    expect(Drawing.fromBuffer(old.writeToBuffer()), sent);
  });

  test('enums are Dart enums and still what the runtime wants', () {
    expect(Side.values, hasLength(3));
    expect(Side.SIDE_PORT, same(Side.SIDE_LEFT));
    expect(Side.valueOf(2), Side.SIDE_RIGHT);
    expect(Side.valueOf(3), isNull);
    expect(Sparse.valueOf(-5), Sparse.SPARSE_BELOW);
    expect('${Side.SIDE_LEFT} ${Side.SIDE_LEFT.value}', 'SIDE_LEFT 1');
    expect(Drawing().anchor, Side.SIDE_UNSPECIFIED);
    final unknown = Drawing.fromBuffer([15 << 3, 99]);
    expect(unknown.anchor, Side.SIDE_UNSPECIFIED);
    expect(unknown.writeToBuffer(), [15 << 3, 99]);
  });
}
