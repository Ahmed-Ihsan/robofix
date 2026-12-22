import 'package:program_model/program_model.dart';
import 'package:test/test.dart';

/// Small made-up blocks, so these tests do not depend on the real ones.
final fakeSpecs = SpecRegistry(const [
  BlockSpec(type: 'x.act', kind: BlockKind.statement, category: 'action'),
  BlockSpec(
    type: 'x.turn',
    kind: BlockKind.statement,
    category: 'motion',
    fields: [
      ChoiceField('direction', [
        'left',
        'right',
        'ahead',
      ], defaultValue: 'right'),
    ],
  ),
  BlockSpec(
    type: 'x.loop',
    kind: BlockKind.statement,
    category: 'loop',
    fields: [IntField('count', min: 2, max: 9, defaultValue: 3)],
    bodies: [BodySpec('body')],
  ),
  BlockSpec(
    type: 'x.choose',
    kind: BlockKind.statement,
    category: 'decision',
    inputs: [InputSpec('condition', ValueType.boolean)],
    bodies: [BodySpec('then'), BodySpec('else')],
  ),
  BlockSpec(
    type: 'x.yes',
    kind: BlockKind.value,
    category: 'decision',
    gives: ValueType.boolean,
  ),
  BlockSpec(
    type: 'x.no',
    kind: BlockKind.value,
    category: 'decision',
    gives: ValueType.boolean,
  ),
  BlockSpec(
    type: 'x.five',
    kind: BlockKind.value,
    category: 'decision',
    gives: ValueType.number,
  ),
]);

Node act(String id) => Node(id: id, type: 'x.act');

Node yes(String id) => Node(id: id, type: 'x.yes');

Node no(String id) => Node(id: id, type: 'x.no');

Node loop(String id, List<Node> body, {int count = 3}) => Node(
  id: id,
  type: 'x.loop',
  fields: {'count': count},
  bodies: {'body': body},
);

Node choose(
  String id, {
  Node? condition,
  List<Node> then = const [],
  List<Node> otherwise = const [],
}) => Node(
  id: id,
  type: 'x.choose',
  inputs: {'condition': condition},
  bodies: {'then': then, 'else': otherwise},
);

Program prog(List<Node> body) => Program(body: body);

/// Every block id in reading order.
List<String> ids(Program program) => [
  for (final node in program.allNodes) node.id,
];

/// The ids inside one body.
List<String> idsIn(Program program, String parentId, String body) => [
  for (final node in program.find(parentId)!.bodies[body]!) node.id,
];

Program ok(EditResult result) => switch (result) {
  Edited(:final program) => program,
  Refused(:final reason) => fail('The edit was refused: $reason'),
};

EditRefusal refusal(EditResult result) => switch (result) {
  Edited() => fail('The edit was accepted'),
  Refused(:final reason) => reason,
};
