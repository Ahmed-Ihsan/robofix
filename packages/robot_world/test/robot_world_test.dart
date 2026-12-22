import 'package:execution_engine/execution_engine.dart';
import 'package:robot_world/robot_world.dart';
import 'package:test/test.dart';

class _Dance extends WorldCommand {
  const _Dance();
}

void main() {
  RobotWorld world(List<String> rows, [Facing facing = Facing.east]) => RobotWorld(RoomMap.parse(rows, facing));
  bool ask(RobotWorld world, WorldQuery question) => world.query(question).isTrue;

  test('moves one tile forward', () {
    final robot = world(['S.']);

    expect(robot.perform(const MoveForward()), isA<CommandOk>());
    expect(robot.position, (x: 1, y: 0));
  });

  test('bumps into walls and edges without moving', () {
    for (final rows in [
      ['S#'],
      ['S'],
    ]) {
      final robot = world(rows);
      final result = robot.perform(const MoveForward());

      expect(result, isA<CommandFailed>().having((r) => r.reason, 'reason', RobotFailure.bumped));
      expect(robot.position, (x: 0, y: 0));
    }
  });

  test('turns without moving', () {
    final robot = world(['S'], Facing.north)..perform(const Turn(TurnDirection.left));
    expect(robot.facing, Facing.west);

    robot
      ..perform(const Turn(TurnDirection.right))
      ..perform(const Turn(TurnDirection.right));
    expect(robot.facing, Facing.east);
    expect(robot.position, (x: 0, y: 0));
  });

  test('repairs the machine it stands on, once', () {
    final robot = world(['SB'])..perform(const MoveForward());

    expect(ask(robot, const IsOnBroken()), isTrue);
    expect(robot.perform(const Repair()), isA<CommandOk>());
    expect(robot.broken, isEmpty);
    expect(robot.fixed, {(x: 1, y: 0)});
    expect(ask(robot, const IsOnBroken()), isFalse);
    expect(
      robot.perform(const Repair()),
      isA<CommandFailed>().having((r) => r.reason, 'reason', RobotFailure.nothingToRepair),
    );
  });

  test('answers about the path from its own point of view', () {
    final robot = world(['S.', '#.']);

    expect(ask(robot, const IsPathClear(PathDirection.ahead)), isTrue);
    expect(ask(robot, const IsPathClear(PathDirection.left)), isFalse);
    expect(ask(robot, const IsPathClear(PathDirection.right)), isFalse);

    robot.perform(const MoveForward());
    expect(ask(robot, const IsPathClear(PathDirection.right)), isTrue);
  });

  test('a question changes nothing', () {
    final robot = world(['SB'])..query(const IsPathClear(PathDirection.ahead));

    expect((robot.position, robot.facing, robot.broken.length), ((x: 0, y: 0), Facing.east, 1));
  });

  test('two worlds from one map do not share repairs', () {
    final map = RoomMap.parse(['SB'], Facing.east);
    RobotWorld(map)
      ..perform(const MoveForward())
      ..perform(const Repair());

    expect(RobotWorld(map).broken, {(x: 1, y: 0)});
  });

  test('refuses commands from another world', () {
    expect(() => world(['S']).perform(const _Dance()), throwsArgumentError);
  });
}
