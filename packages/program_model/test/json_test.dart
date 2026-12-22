import 'dart:convert';

import 'package:program_model/program_model.dart';
import 'package:test/test.dart';

Map<String, Object?> _programWith(List<Object?> body) => {
  'schemaVersion': 1,
  'body': body,
  'definitions': <Object?>[],
};

void main() {
  const loop = Node(
    id: 'n1',
    type: 'core.repeat',
    fields: {'count': 6},
    bodies: {
      'body': [Node(id: 'n2', type: 'robot.move')],
    },
  );

  test('saving and loading gives an equal program', () {
    const program = Program(
      body: [
        loop,
        Node(
          id: 'n3',
          type: 'core.if',
          inputs: {'condition': null},
          bodies: {'then': []},
        ),
      ],
      definitions: [Node(id: 'n4', type: 'core.define')],
    );
    final text = jsonEncode(programToJson(program));

    expect(programFromJson(jsonDecode(text) as Map<String, Object?>), program);
  });

  test('leaves empty parts out of the saved text', () {
    final json = programToJson(
      const Program(
        body: [Node(id: 'n1', type: 'robot.move')],
      ),
    );

    expect(json['body'], [
      {'id': 'n1', 'type': 'robot.move'},
    ]);
  });

  test('missing definitions load as empty', () {
    final program = programFromJson({'schemaVersion': 1, 'body': <Object?>[]});

    expect(program, const Program());
  });

  test('a loaded program cannot be changed', () {
    final program = programFromJson(
      _programWith(
        [
          programToJson(const Program(body: [loop]))['body']! as List<Object?>,
        ].expand((list) => list).toList(),
      ),
    );

    expect(() => program.body.add(loop), throwsUnsupportedError);
    expect(
      () => program.body.first.fields['count'] = 9,
      throwsUnsupportedError,
    );
    expect(
      () => program.body.first.bodies['body']!.clear(),
      throwsUnsupportedError,
    );
  });

  group('rejects', () {
    final broken = <String, List<Object?>>{
      'a block without an id': [
        {'type': 'robot.move'},
      ],
      'a block without a type': [
        {'id': 'n1'},
      ],
      'a block that is not an object': ['robot.move'],
      'a body that is not a list': [
        {
          'id': 'n1',
          'type': 'x',
          'bodies': {'body': 3},
        },
      ],
      'an empty field value': [
        {
          'id': 'n1',
          'type': 'x',
          'fields': {'count': null},
        },
      ],
      'the same id twice': [
        {'id': 'a', 'type': 'x'},
        {'id': 'a', 'type': 'x'},
      ],
    };
    for (final MapEntry(key: name, value: body) in broken.entries) {
      test(
        name,
        () => expect(
          () => programFromJson(_programWith(body)),
          throwsFormatException,
        ),
      );
    }

    test('a newer version', () {
      expect(
        () => programFromJson({'schemaVersion': 2, 'body': <Object?>[]}),
        throwsFormatException,
      );
    });
    test('a missing version', () {
      expect(
        () => programFromJson({'body': <Object?>[]}),
        throwsFormatException,
      );
    });
    test('a program without a body', () {
      expect(
        () => programFromJson({'schemaVersion': 1}),
        throwsFormatException,
      );
    });
  });
}
