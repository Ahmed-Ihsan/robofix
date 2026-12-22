import 'dart:io';
import 'dart:isolate';

import 'package:block_packs/block_packs.dart';
import 'package:level_kit/level_kit.dart';
import 'package:program_model/program_model.dart';

import 'levels.dart';

/// Whether [program] passes every room of [level].
bool solves(Level level, Program program, BlockLibrary library) {
  final runner = LevelRunner(level: level, program: program, executors: library.executors);
  while (!runner.isOver) {
    if (runner.step().any((event) => event is LevelSolved)) return true;
  }
  return false;
}

/// Tries every program with fewer statements than the tidy number, using only
/// the blocks and choices the level offers. Nesting is not limited, so this
/// searches slightly more than a player could build.
///
/// With [parts], only every [parts]-th program is tried, starting at [part].
bool existsShorterSolution(Level level, BlockLibrary library, {int part = 0, int parts = 1}) {
  var number = 0;
  final search = _Search(level, library);
  for (var size = 1; size < level.tidyBlocks!; size++) {
    for (final body in search.lists(size)) {
      if (number++ % parts != part) continue;
      if (solves(level, Program(body: body), library)) return true;
    }
  }
  return false;
}

/// The same complete search, shared between a few processor cores.
/// The level is read again in each part, because parts share no memory.
Future<bool> existsShorterSolutionInParallel(int levelNumber) async {
  final parts = (Platform.numberOfProcessors ~/ 2).clamp(1, 6);
  final found = await Future.wait([
    for (var part = 0; part < parts; part++)
      Isolate.run(() => existsShorterSolution(loadLevel(levelNumber), mvpLibrary, part: part, parts: parts)),
  ]);
  return found.contains(true);
}

class _Search {
  _Search(this.level, this.library) {
    for (final entry in level.palette) {
      final spec = library.specs[entry.type]!;
      final variants = _variants(spec, entry);
      spec.kind == BlockKind.value ? conditions.addAll(variants) : statements.add((spec, variants));
    }
  }

  final Level level;
  final BlockLibrary library;
  final List<Node> conditions = [];
  final List<(BlockSpec, List<Node>)> statements = [];

  /// Lists up to this size are few, and are used again and again.
  static const _largestKept = 2;
  final Map<int, List<List<Node>>> _lists = {};

  /// Every list of statements that counts [size] in total. Programs are made
  /// one at a time: level 10 has about a million, too many to keep in memory.
  Iterable<List<Node>> lists(int size) {
    if (size > _largestKept) return _makeLists(size);
    return _lists[size] ??= _makeLists(size).toList();
  }

  Iterable<List<Node>> _makeLists(int size) sync* {
    if (size == 0) {
      yield const [];
      return;
    }
    for (var first = 1; first <= size; first++) {
      for (final block in _blocksOf(first)) {
        for (final rest in lists(size - first)) {
          yield [block, ...rest];
        }
      }
    }
  }

  /// Every single statement that counts [size], including what is inside it.
  Iterable<Node> _blocksOf(int size) sync* {
    for (final (spec, variants) in statements) {
      if (!spec.isContainer && size > 1) continue;
      for (final bodies in _splitBodies(spec.bodies, size - 1)) {
        for (final variant in variants) {
          for (final node in _fillInputs(spec, variant)) {
            yield node.copyWith(bodies: bodies);
          }
        }
      }
    }
  }

  Iterable<Node> _fillInputs(BlockSpec spec, Node node) => spec.inputs.isEmpty
      ? [node]
      : [
          for (final condition in conditions) node.copyWith(inputs: {spec.inputs.single.name: condition}),
        ];

  Iterable<Map<String, List<Node>>> _splitBodies(List<BodySpec> bodies, int size) sync* {
    if (bodies.isEmpty) {
      if (size == 0) yield const {};
      return;
    }
    if (bodies.length == 1) {
      for (final list in lists(size)) {
        yield {bodies.single.name: list};
      }
      return;
    }
    for (var inFirst = 0; inFirst <= size; inFirst++) {
      for (final list in lists(inFirst)) {
        for (final others in _splitBodies(bodies.sublist(1), size - inFirst)) {
          yield {bodies.first.name: list, ...others};
        }
      }
    }
  }

  List<Node> _variants(BlockSpec spec, PaletteEntry entry) {
    var nodes = [spec.create('x')];
    for (final field in spec.fields) {
      final values = switch (field) {
        IntField(:final min, :final max) => <Object>[for (var value = min; value <= max; value++) value],
        ChoiceField(:final options) => <Object>[...options],
      };
      final allowed = entry.allow[field.name] ?? values;
      nodes = [
        for (final node in nodes)
          for (final value in values.where(allowed.contains))
            node.copyWith(fields: {...node.fields, field.name: value}),
      ];
    }
    return nodes;
  }
}
