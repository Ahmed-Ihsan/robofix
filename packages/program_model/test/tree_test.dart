import 'package:program_model/program_model.dart';
import 'package:test/test.dart';

const _loop = Node(
  id: 'n1',
  type: 'core.repeat',
  fields: {'count': 6},
  bodies: {
    'body': [Node(id: 'n2', type: 'robot.move')],
  },
);

void main() {
  test('finds nested blocks and their place', () {
    const program = Program(body: [_loop]);

    expect(program.find('n2')!.type, 'robot.move');
    expect(program.locate('n2')!.target, const BodyTarget('n1', 'body', 0));
    expect(program.locate('n2')!.depth, 2);
    expect(program.locate('n1')!.target, const BodyTarget(null, mainBody, 0));
    expect(program.locate('n1')!.depth, 1);
    expect(program.find('missing'), isNull);
    expect(program.locate('missing'), isNull);
  });

  test('finds a condition, which sits as deep as its block', () {
    const program = Program(
      body: [
        Node(
          id: 'n1',
          type: 'core.if',
          inputs: {'condition': Node(id: 'n2', type: 'robot.on_broken')},
        ),
      ],
    );

    expect(program.locate('n2')!.target, const InputTarget('n1', 'condition'));
    expect(program.locate('n2')!.depth, 1);
  });

  test('lists blocks in reading order, conditions before bodies', () {
    const program = Program(
      body: [
        Node(
          id: 'n1',
          type: 'core.if',
          bodies: {
            'then': [Node(id: 'n3', type: 'robot.repair')],
          },
          inputs: {'condition': Node(id: 'n2', type: 'robot.on_broken')},
        ),
        Node(id: 'n4', type: 'robot.move'),
      ],
    );

    expect(program.allNodes.map((node) => node.id), ['n1', 'n2', 'n3', 'n4']);
  });

  test('programs with the same content are equal', () {
    final copy = Program(body: [_loop.copyWith()]);

    expect(copy, const Program(body: [_loop]));
    expect(copy.hashCode, const Program(body: [_loop]).hashCode);
    expect(
      Program(
        body: [
          _loop.copyWith(fields: const {'count': 5}),
        ],
      ),
      isNot(const Program(body: [_loop])),
    );
  });
}
