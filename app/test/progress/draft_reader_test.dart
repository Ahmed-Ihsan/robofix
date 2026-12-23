import 'package:flutter_test/flutter_test.dart';
import 'package:level_kit/level_kit.dart';
import 'package:program_model/program_model.dart';
import 'package:robofix/progress/draft_reader.dart';

import '../support/levels.dart';

void main() {
  Program? again(int number, Program program) => readDraft(loadLevel(number), programToJson(program));
  final onBroken = Node(id: 'c', type: 'robot.on_broken');
  Node ifBlock(String id, {Node? condition}) => Node(
    id: id,
    type: 'core.if',
    inputs: {'condition': condition},
    bodies: {
      'then': [move('$id-m')],
    },
  );

  test('no draft', () => expect(readDraft(loadLevel(1), null), isNull));

  test('unfinished work comes back as it was', () {
    final level7 = loadLevel(7);
    final editor = editorFor(level7)..applyMoves((level7.hints.last! as PlaceHint).moves);
    final moved = editor.program;
    for (final (number, program) in [
      (1, const Program()),
      (8, Program(body: [ifBlock('i')])),
      (
        8,
        Program(
          body: [
            repeat('l', 5, [ifBlock('i', condition: onBroken)]),
          ],
        ),
      ),
      (10, loadLevel(10).solution!),
      (7, moved),
      (4, Program(body: [move('n1')])),
    ]) {
      expect(again(number, program), program, reason: 'level $number');
    }
  });

  test('damaged work is dropped', () {
    final level7 = loadLevel(7).starter;
    for (final (number, program, reason) in [
      (
        1,
        Program(
          body: [Node(id: 'x', type: 'robot.jump')],
        ),
        'an unknown block',
      ),
      (1, Program(body: [repair('x')]), 'a block this level does not have'),
      (5, Program(body: [repeat('x', 99, [])]), 'a number out of range'),
      (8, Program(body: [onBroken]), 'a condition among the commands'),
      (5, Program(body: [move('a'), move('b'), move('c'), move('d')]), 'too many blocks'),
      (7, Program(body: level7.body.take(1).toList()), 'a lost block'),
      (7, Program(body: [...level7.body, move('extra')]), 'an extra block'),
      (7, const Program(), 'all blocks lost'),
      (
        8,
        Program(
          body: [
            repeat('a', 2, [
              repeat('b', 2, [repeat('c', 2, [])]),
            ]),
          ],
        ),
        'too deep',
      ),
      (1, Program(body: [move('a')], definitions: [move('b')]), 'definitions'),
    ]) {
      expect(again(number, program), isNull, reason: reason);
    }
    expect(readDraft(loadLevel(1), {'schemaVersion': 9, 'body': <Object?>[]}), isNull);
    expect(readDraft(loadLevel(1), {'body': 'x'}), isNull);
  });

  test('a predict level has no draft', () {
    final Level level = loadLevel(6);
    expect(readDraft(level, programToJson(Program(body: [move('a')]))), isNull);
  });
}
