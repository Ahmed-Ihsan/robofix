import 'package:block_packs/block_packs.dart';
import 'package:program_model/program_model.dart';
import 'package:test/test.dart';

String _python(List<Node> body) => codeText(codeView(Program(body: body), mvpLibrary.emitters));

Node _path(String id, String direction) => Node(id: id, type: 'robot.path_clear', fields: {'direction': direction});

void main() {
  test('simple commands', () {
    expect(
      _python(const [
        Node(id: 'n1', type: 'robot.move'),
        Node(id: 'n2', type: 'robot.turn', fields: {'direction': 'left'}),
        Node(id: 'n3', type: 'robot.turn', fields: {'direction': 'right'}),
        Node(id: 'n4', type: 'robot.repair'),
      ]),
      'robot.move()\nrobot.turn_left()\nrobot.turn_right()\nrobot.repair()',
    );
  });

  test('a turn without its direction, from a damaged program, still shows', () {
    expect(_python(const [Node(id: 'n1', type: 'robot.turn')]), 'robot.turn____()');
  });

  test('loops and decisions', () {
    expect(
      _python([
        Node(
          id: 'n1',
          type: 'core.repeat',
          fields: const {'count': 8},
          bodies: {
            'body': [
              Node(
                id: 'n2',
                type: 'core.if_else',
                inputs: {'condition': _path('n3', 'ahead')},
                bodies: const {
                  'then': [Node(id: 'n4', type: 'robot.move')],
                  'else': [
                    Node(id: 'n5', type: 'robot.turn', fields: {'direction': 'right'}),
                  ],
                },
              ),
              const Node(
                id: 'n6',
                type: 'core.if',
                inputs: {'condition': Node(id: 'n7', type: 'robot.on_broken')},
                bodies: {
                  'then': [Node(id: 'n8', type: 'robot.repair')],
                },
              ),
            ],
          },
        ),
      ]),
      '''
for step in range(8):
    if robot.path_ahead():
        robot.move()
    else:
        robot.turn_right()
    if robot.on_broken():
        robot.repair()''',
    );
  });

  test('the other two path questions', () {
    Node check(String id, String direction) =>
        Node(id: id, type: 'core.if', inputs: {'condition': _path('$id-q', direction)}, bodies: const {'then': []});

    expect(
      _python([check('a', 'left'), check('b', 'right')]),
      'if robot.path_left():\n    pass\nif robot.path_right():\n    pass',
    );
  });

  test('unfinished blocks show what is missing', () {
    const empty = Node(id: 'n1', type: 'core.if', inputs: {'condition': null}, bodies: {'then': []});
    const noCount = Node(id: 'n2', type: 'core.repeat', bodies: {'body': []});

    expect(_python(const [empty, noCount]), 'if ___:\n    pass\nfor step in range(___):\n    pass');
  });
}
