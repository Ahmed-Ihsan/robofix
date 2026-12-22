import 'package:program_model/program_model.dart';
import 'package:test/test.dart';

import 'support/fake_specs.dart';

void main() {
  List<ProgramIssue> check(List<Node> body, {AllowedBlocks? allowed}) =>
      validateProgram(prog(body), fakeSpecs, allowed: allowed);

  test('an empty program is the only issue', () {
    expect(check([]), const [ProgramIssue(IssueKind.emptyProgram)]);
  });

  test('a complete program has no issues', () {
    expect(
      check([
        choose('c', condition: yes('y'), then: [act('a')]),
      ]),
      isEmpty,
    );
  });

  test('an empty loop is allowed', () => expect(check([loop('l', [])]), isEmpty));

  test('points to a decision without a condition', () {
    expect(check([choose('c')]), const [ProgramIssue(IssueKind.emptyCondition, 'c')]);
  });

  test('notices a condition slot missing from the saved text', () {
    const saved = Node(id: 'c', type: 'x.choose', bodies: {'then': [], 'else': []});

    expect(check([saved]), const [ProgramIssue(IssueKind.emptyCondition, 'c')]);
  });

  test('lists several issues in reading order', () {
    expect(
      check([
        loop('l', [choose('c')]),
        const Node(id: 'g', type: 'x.gone'),
      ]),
      const [ProgramIssue(IssueKind.emptyCondition, 'c'), ProgramIssue(IssueKind.unknownBlock, 'g')],
    );
  });

  test('points to a setting outside its limits, or missing', () {
    expect(check([loop('l', [], count: 12)]), const [ProgramIssue(IssueKind.badField, 'l')]);
    expect(check([const Node(id: 'l', type: 'x.loop')]), const [ProgramIssue(IssueKind.badField, 'l')]);
  });

  group('points to a block in a place where its kind cannot be', () {
    void isWrong(String id, List<Node> body) => expect(check(body), [ProgramIssue(IssueKind.wrongKind, id)]);

    test('a command as a condition', () => isWrong('a', [choose('c', condition: act('a'))]));

    test('a number as a condition', () {
      isWrong('five', [
        choose(
          'c',
          condition: const Node(id: 'five', type: 'x.five'),
        ),
      ]);
    });

    test('a condition as a command', () {
      isWrong('y', [yes('y')]);
      isWrong('y', [
        loop('l', [yes('y')]),
      ]);
    });

    test('a block with a body or a slot that it does not have', () {
      isWrong('a', [
        Node(
          id: 'a',
          type: 'x.act',
          bodies: {
            'body': [act('b')],
          },
        ),
      ]);
      isWrong('a', [
        Node(id: 'a', type: 'x.act', inputs: {'condition': yes('y')}),
      ]);
    });
  });

  test('points to a block the level does not offer', () {
    expect(check([act('a'), loop('l', [])], allowed: const AllowedBlocks({'x.act'})), const [
      ProgramIssue(IssueKind.notAllowed, 'l'),
    ]);
  });

  test('points to a choice the level does not offer', () {
    const onlyAhead = AllowedBlocks(
      {'x.turn'},
      choices: {
        'x.turn': {
          'direction': ['ahead'],
        },
      },
    );
    const ahead = Node(id: 't', type: 'x.turn', fields: {'direction': 'ahead'});
    const left = Node(id: 'u', type: 'x.turn', fields: {'direction': 'left'});

    expect(check([ahead, left], allowed: onlyAhead), const [ProgramIssue(IssueKind.notAllowed, 'u')]);
  });
}
