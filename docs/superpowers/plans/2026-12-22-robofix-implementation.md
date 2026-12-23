# RoboFix Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build and release RoboFix, an offline Android puzzle game in Arabic and English that teaches programming to ages 8–15.

**Architecture:** The player's program is an immutable tree of generic nodes. Five pure Dart packages hold the program, engine, blocks, robot rules and levels; two Flutter packages draw the editor and the workshop; one app connects them. The engine returns events and never waits for animations.

**Tech Stack:** Flutter 3.50.4 (Dart 3.14.4), shared_preferences, audioplayers, url_launcher, Android.

**Spec:** [2026-12-22-robofix-design.md](../specs/2026-12-22-robofix-design.md). Screens: [English](../specs/2026-12-22-robofix-screens.html), [Arabic](../specs/2026-12-22-robofix-screens-ar.html).

## How this plan is organised

- **Part A (M0 and M1)** is ready to build: every step is written out.
- **Part B (M2 to M7)** lists every task with its main tests, the names other tasks rely on, and a finish line for each milestone. Before each milestone starts, its tasks are expanded into steps like Part A. The M0 drag test can change how dragging works, so writing Task 17's steps now would be guesswork.
- **[You]** marks work that needs a person: a phone, an account, a decision or a reviewer.
- M1 has no screens, so it can be built while the M0 phone test is waiting. Tasks 13–16 of M2 do not depend on that test and were approved on 2026-12-23 and may be built now. **Task 17 must not start until the M0 gate passes.**

## Global Constraints

- Dart SDK `^3.14.0`. Flutter `3.50.4` stable. Android only.
- Outside packages in the app: `shared_preferences ^2.5.6`, `audioplayers ^6.8.1`, `url_launcher ^6.3.3`. Nothing else without asking.
- Material widgets come from Flutter's own package: `import 'package:material_ui/material_ui.dart'` (`material_ui ^1.1.0`). The old `package:flutter/material.dart` is deprecated in Flutter 3.50. Task 13 adds `material_ui` to `block_editor`.
- `flutter_test` and `flutter_localizations` choose their own versions of `test` packages and `intl`. The workspace has one shared version list, so write `test: any` and `intl: any`, and commit `pubspec.lock`.
- `program_model`, `execution_engine`, `block_packs`, `robot_world`, `level_kit`: no Flutter import.
- Allowed imports between packages: only the arrows in spec section 3.1. `depend_on_referenced_packages` is an error.
- State: `ChangeNotifier` only. No state-management package.
- The release app has no internet permission. No accounts, ads, analytics or tracking.
- Layout uses `start` and `end`, never `left` and `right`. Workshop maps, turn icons, the Run icon and Python never mirror.
- Touch targets: at least 48 dp. Smallest supported width: 360 dp.
- Text comes only from the `.arb` and level text files. Nothing is written directly in a widget.
- Block count, nesting and message rules: spec sections 5.1 to 5.4, exactly.
- Commit after every task. Commit messages end with the attribution line the session gives.

**Ready-made content.** Copy these files; do not retype them.

| Source | Contains | Goes to |
|---|---|---|
| `docs/content/app_en.arb`, `app_ar.arb` | 129 interface texts | `app/lib/l10n/` |
| `docs/content/levels_en.json`, `levels_ar.json` | Titles, stories, hints, what was learned | `app/assets/levels/text/en.json`, `ar.json` |
| `docs/content/levels/w1_l01.json` … `w1_l10.json` | The ten levels | `app/assets/levels/world_1/` |
| `docs/content/art/pictures.json`, `icons.json` | Bolt, machines, dock and 32 icons as drawing commands | `packages/game_scene/assets/art/` |
| `docs/content/checks/engine_trace.py` | Working model of the engine's step rule | Reference for Task 7 |

**Tokens in text.** `{count, plural, …}` is handled by Flutter. Square brackets such as `[n]` or `[condition]` are ours: the app replaces them later, so a token can become a number in either digit style, or a small control inside a block.

## Review Focus

Situations the specification does not describe, most likely first. Each has a test in the task shown.

1. **The app is closed or killed during a run or a drag.** The program must be there when the player returns, in editing state. (Tasks 21 and 24)
2. **Fast double taps on Run or Next.** One action only: no second run, no skipped level. (Two taps on Undo do undo two edits.) (Tasks 21 and 25)
3. **Very large system text (200%).** Labels wrap or scroll; no button disappears. (Tasks 15 and 33)
4. **The window changes shape:** split screen, folding phones, tablet rotation. The layout changes; program, run and selection stay. (Tasks 22 and 34)
5. **Two fingers drag at once, or a call interrupts a drag.** Only one drag is active; an interrupted drag puts the block back. (Task 17)

---

# Part A: ready to build

# M0. Setup and drag test

### Task 1: Tools, repository and workspace

**If the Android tools are not ready:** do every step except 2 and 7, then continue with Tasks 3 to 12, which need only Flutter. Steps 2 and 7 must be finished before Task 2.

**Files:**
- Create: `.gitignore`, `pubspec.yaml`, `analysis_options.yaml`, `tool/check.sh`, `README.md`
- Create: `packages/{program_model,execution_engine,robot_world,block_packs,level_kit}/pubspec.yaml` and `lib/<name>.dart`
- Create: `packages/{block_editor,game_scene}/pubspec.yaml` and `lib/<name>.dart`
- Create: `app/` with `flutter create`

**Interfaces:**
- Produces: `tool/check.sh`, which formats, analyses and tests everything. Every later task ends by running it.

- [x] **Step 1: Install Flutter**

```bash
mkdir -p ~/development && cd ~/development
curl -LO https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.50.4-stable.tar.xz
echo "42e2c5ae1fb14b1653570b17d5f7b30d11cc3fb412d03e695ef8150bb8abf468  flutter_linux_3.50.4-stable.tar.xz" | sha256sum -c
tar xf flutter_linux_3.50.4-stable.tar.xz
```

Expected: `OK`. Add `~/development/flutter/bin` to `PATH`; `flutter --version` prints `3.50.4`.

- [ ] **Step 2: [You] Install the Android tools**

Install Android Studio, open its SDK Manager, and install the latest SDK Platform, Build-Tools, Command-line Tools and Platform-Tools. Install the Java compiler with `sudo dnf install java-25-openjdk-devel`. Read and accept the licences yourself with `flutter doctor --android-licenses`.

Expected: `flutter doctor` shows a tick for "Android toolchain".

- [x] **Step 3: Start the repository and commit the documents**

`.gitignore`: `.dart_tool/`, `build/`, `.idea/`, `*.iml`, `local.properties`, `key.properties`, `*.jks`, `*.keystore`, `__pycache__/`.

```bash
git init -b main && git add .gitignore docs notes.md && git commit -m "docs: add approved specification, designs and plan"
git switch -c m0-m1-foundation
```

- [x] **Step 4: Create the app and packages**

```bash
flutter create --platforms android --org app.robofix --project-name robofix app
```

Delete `app/analysis_options.yaml`, because it would hide the shared rules, and the generated `app/test/widget_test.dart`. Set `applicationId = "app.robofix.game"`. **[You]** confirm or change this before the first upload to Google Play; it can never change afterwards.

Root `pubspec.yaml`: name `robofix_workspace`, `publish_to: none`, SDK `^3.14.0`, `workspace: [app, packages/*]`, dev dependency `flutter_lints: ^6.0.0`. Every member has `publish_to: none` and `resolution: workspace`. Dependencies between packages:

| Package | Depends on | Extra dev dependency |
|---|---|---|
| `program_model` | – | – |
| `execution_engine` | `program_model` | – |
| `robot_world` | `execution_engine` | – |
| `block_packs` | `program_model`, `execution_engine`, `robot_world` | – |
| `level_kit` | `program_model`, `execution_engine`, `robot_world` | `block_packs` |
| `block_editor` | `flutter`, `program_model` | `block_packs` |
| `game_scene` | `flutter`, `robot_world` | `execution_engine` |
| `app` | all of the above and the outside packages | `integration_test` |

- [x] **Step 5: Add the shared checks**

`analysis_options.yaml` includes `package:flutter_lints/flutter.yaml`, enables `strict-casts` and `strict-inference`, and sets `depend_on_referenced_packages` to `error`.

`tool/check.sh` (`set -euo pipefail`): `dart format --output=none --set-exit-if-changed app packages`, then `flutter analyze`, then `dart test` in each pure package and `flutter test` in each Flutter package that has a `test/` folder.

- [x] **Step 6: Prove the architecture check works**

Temporarily add `import 'package:robot_world/robot_world.dart';` to `program_model.dart`.
Run: `flutter analyze`
Expected: error `depend_on_referenced_packages`. Remove the line. Expected now: `No issues found!`

- [ ] **Step 7: Prove a release build works on this computer**

Run: `cd app && flutter build apk --release`
Expected: `Built build/app/outputs/flutter-apk/app-release.apk`.

If the Android Gradle plugin version in `android/settings.gradle.kts` is 9.3.0 or 9.3.1, set it to `9.3.2`, which fixes a crash in the release checks. If the build rejects Java 25, install Temurin 21 and run `flutter config --jdk-dir=<path>`. Write the working versions in `README.md`.

- [x] **Step 8: Commit**

```bash
git add -A && git commit -m "chore: create workspace, packages and checks"
```

### Task 2: Throwaway drag prototype and gate

**Files:**
- Create: `prototypes/drag_test/` (a separate Flutter project, not part of the workspace; deleted after the gate)

**Interfaces:**
- Produces: a written decision in `docs/decisions/0001-drag-interaction.md`. No code is reused.

- [x] **Step 1: Build one screen with hard-coded blocks**

- Top 40%: a plain blue box. Middle: the program. Bottom: palette with six tiles.
- Blocks: Move, Turn, Repair, Repeat, If, If/Else, drawn as in the screen designs, nested to three levels.
- Lift a palette tile by dragging upward; swiping sideways scrolls the palette. Lift a program block by its handle or a long press.
- A gap opens where the block will land. The program scrolls when a drag is within 56 dp of its edge. Dropping on the palette deletes.
- Two buttons: Arabic/English direction, and Clear. A timer starts at the first touch.

- [ ] **Step 2: [You] Test on a real low-cost phone**

Use a phone with about 3–4 GB of memory. Run `flutter run --profile`. Build the level 10 program three times by dragging, in Arabic and in English:

```python
for step in range(8):
    if robot.path_ahead():
        robot.move()
    else:
        robot.turn_right()
    if robot.on_broken():
        robot.repair()
```

- [ ] **Step 3: Compare with the gate**

| Measure | Pass |
|---|---|
| Third attempt | Under 90 seconds |
| Blocks landing in the wrong place, third attempt | At most 2 |
| Slow frames while dragging (performance overlay) | No visible stutter; fewer than 5% over 16 ms |
| Labels at the third level, 360 dp wide | Readable in both languages |
| One other person, ideally a child aged 8–11 | Places a block inside Repeat without being told how |

**Pass:** continue to M2 after M1. **Fail:** stop, record why, and change spec section 5.2 together before M2.

- [ ] **Step 4: Record the decision, delete the prototype and commit**

```bash
git rm -r --cached prototypes 2>/dev/null; rm -rf prototypes
git add docs/decisions && git commit -m "docs: record drag test result"
```

# M1. The brain

All M1 work is pure Dart. Write each test first, see it fail, then write the code. Run a package's tests from its folder with `dart test`.

### Task 3: Program tree and saving

**Files:**
- Create: `packages/program_model/lib/src/tree/{program,node,target}.dart`, `lib/src/json/program_json.dart`
- Test: `packages/program_model/test/{tree,json}_test.dart`

**Interfaces:**
- Produces:

```dart
final class Node {
  const Node({required this.id, required this.type, this.fields = const {}, this.inputs = const {}, this.bodies = const {}});
  final String id, type;
  final Map<String, Object> fields;
  final Map<String, Node?> inputs;
  final Map<String, List<Node>> bodies;
  Node copyWith({String? id, Map<String, Object>? fields, Map<String, Node?>? inputs, Map<String, List<Node>>? bodies});
}
final class Program {
  const Program({this.schemaVersion = 1, this.body = const [], this.definitions = const []});
  Iterable<Node> get allNodes;        // depth first; inputs before bodies
  Node? find(String id);
  Location? locate(String id);
}
final class Location { final Target target; final int depth; }   // main program = depth 1
sealed class Target {}
final class BodyTarget extends Target { const BodyTarget(this.parentId, this.bodyName, this.index); final String? parentId; final String bodyName; final int index; }
final class InputTarget extends Target { const InputTarget(this.parentId, this.inputName); final String parentId, inputName; }
const mainBody = 'main';              // BodyTarget(null, mainBody, i)
Program programFromJson(Map<String, Object?> json);   // throws FormatException
Map<String, Object?> programToJson(Program program);
```

`Node`, `Program` and both targets use deep value equality.

- [x] **Step 1: Write the failing tests**

```dart
final loop = Node(id: 'n1', type: 'core.repeat', fields: {'count': 6}, bodies: {'body': [Node(id: 'n2', type: 'robot.move')]});

test('finds nested blocks and their place', () {
  final p = Program(body: [loop]);
  expect(p.find('n2')!.type, 'robot.move');
  expect(p.locate('n2')!.target, const BodyTarget('n1', 'body', 0));
  expect(p.locate('n2')!.depth, 2);
  expect(p.find('missing'), isNull);
});
test('saving and loading gives an equal program', () {
  final p = Program(body: [loop]);
  expect(programFromJson(jsonDecode(jsonEncode(programToJson(p)))), p);
});
test('lists cannot be changed after loading', () {
  final p = programFromJson({'schemaVersion': 1, 'body': [], 'definitions': []});
  expect(() => p.body.add(loop), throwsUnsupportedError);
});
for (final (name, bad) in [
  ('no id', {'type': 'robot.move'}), ('no type', {'id': 'n1'}), ('body is not a list', {'id': 'n1', 'type': 'x', 'bodies': {'body': 3}}),
]) {
  test('rejects a block with $name', () => expect(() => programFromJson({'schemaVersion': 1, 'body': [bad]}), throwsFormatException));
}
test('rejects repeated ids', () => expect(() => programFromJson({'schemaVersion': 1, 'body': [{'id': 'a', 'type': 'x'}, {'id': 'a', 'type': 'x'}]}), throwsFormatException));
test('rejects a newer version', () => expect(() => programFromJson({'schemaVersion': 2, 'body': []}), throwsFormatException));
```

- [x] **Step 2:** Run `dart test`. Expected: compile errors for the missing types.
- [x] **Step 3:** Implement the interfaces above. Leave empty maps out of the JSON. Missing `fields`, `inputs`, `bodies` and `definitions` load as empty.
- [x] **Step 4:** Run `dart test`. Expected: all pass.
- [x] **Step 5:** `git add -A && git commit -m "feat(program_model): add program tree and JSON"`

### Task 4: Block specifications and edits

**Files:**
- Create: `packages/program_model/lib/src/specs/{block_spec,spec_registry}.dart`, `lib/src/editing/{program_edits,id_source,edit_history,tap_targets}.dart`
- Test: `packages/program_model/test/{edits,history,tap_targets}_test.dart`, `test/support/fake_specs.dart`

**Interfaces:**
- Consumes: Task 3.
- Produces:

```dart
enum BlockKind { statement, value, definition }
enum ValueType { boolean, number }
sealed class FieldSpec { String get name; Object get defaultValue; bool accepts(Object value); }
final class IntField extends FieldSpec { const IntField(this.name, {required this.min, required this.max, required this.defaultValue}); }
final class ChoiceField extends FieldSpec { const ChoiceField(this.name, this.options, {required this.defaultValue}); final List<String> options; }
final class InputSpec { const InputSpec(this.name, this.accepts); final ValueType accepts; }
final class BodySpec { const BodySpec(this.name); }
final class BlockSpec {
  const BlockSpec({required this.type, required this.kind, required this.category, this.gives, this.fields = const [], this.inputs = const [], this.bodies = const []});
  final ValueType? gives;             // value blocks only
  bool get isContainer;               // has at least one body
  Node create(String id, {Map<String, Object> fields = const {}});   // fills defaults, null inputs, empty bodies
}
final class SpecRegistry { SpecRegistry(Iterable<BlockSpec> specs); BlockSpec? operator [](String type); Iterable<BlockSpec> get all; int countStatements(Program p); }

final class IdSource { IdSource.after(Program p, {Iterable<String> reserved}); String next(); }   // n1, n2, … skipping used and reserved ids
final class EditLimits { const EditLimits({this.maxBlocks, this.maxDepth = 3}); }
enum EditRefusal { notFound, intoItself, tooDeep, tooManyBlocks, wrongKind, badValue }
sealed class EditResult {}
final class Edited extends EditResult { final Program program; }
final class Refused extends EditResult { final EditRefusal reason; }
final class ProgramEdits {
  const ProgramEdits(this.specs, {this.limits = const EditLimits()});
  EditResult insert(Program p, Node node, Target at);
  EditResult move(Program p, String nodeId, Target to);
  EditResult remove(Program p, String nodeId);
  EditResult duplicate(Program p, String nodeId, IdSource ids);
  EditResult setField(Program p, String nodeId, String name, Object value);
}
final class EditHistory { EditHistory(Program initial); Program get current; bool get canUndo, canRedo; void push(Program p); void undo(); void redo(); }  // keeps 100 steps

Target addTarget(Program p, SpecRegistry specs, String? selectedId);
Target? stepUp(Program p, SpecRegistry specs, String nodeId);
Target? stepDown(Program p, SpecRegistry specs, String nodeId);
```

**Rules the tests fix:**
- A `BodyTarget` index means the position *before* the edit. `move` corrects it when the block leaves the same list.
- Statements may be at depth 1–3. A container may be at depth 1–2. Moving a block checks everything inside it.
- `insert` into a filled input replaces the value. `move` into a filled input swaps the two values.
- `duplicate` places the copy directly after the original.
- `stepUp` and `stepDown` make every drag possible by tapping: enter the end (or start) of a neighbouring container if depth allows, leave a container at its edge, move between Then and Else; otherwise swap with the neighbour. At the end of the program they return `null`.

- [x] **Step 1: Write the fake specs.** `x.act` (statement), `x.loop` (body `body`, `IntField count` 2–9, default 3), `x.choose` (input `condition` boolean; bodies `then`, `else`), `x.yes` and `x.no` (boolean values). Helpers: `act(id)`, `loop(id, List<Node>)`, `choose(id, {Node? condition, List<Node> then, List<Node> otherwise})`, `yes(id)`, `no(id)`, `prog(List<Node>)`, `ids(Program)` (ids of `allNodes`), `ok(EditResult)` (returns the program or fails the test).

- [x] **Step 2: Write the failing tests**

```dart
final edits = ProgramEdits(fakeSpecs);
test('insert puts a block at an index', () => expect(ids(ok(edits.insert(prog([act('a'), act('b')]), act('c'), const BodyTarget(null, mainBody, 1)))), ['a', 'c', 'b']));
test('moving down in the same list lands before the old index', () => expect(ids(ok(edits.move(prog([act('a'), act('b'), act('c')]), 'a', const BodyTarget(null, mainBody, 2)))), ['b', 'a', 'c']));
test('a block cannot move into itself', () => expect((edits.move(prog([loop('l', [loop('m', [])])]), 'l', const BodyTarget('m', 'body', 0)) as Refused).reason, EditRefusal.intoItself));
test('a container is refused at depth 3', () => expect((edits.insert(prog([loop('l', [loop('m', [])])]), loop('k', []), const BodyTarget('m', 'body', 0)) as Refused).reason, EditRefusal.tooDeep));
test('a simple block is allowed at depth 3', () => ok(edits.insert(prog([loop('l', [loop('m', [])])]), act('a'), const BodyTarget('m', 'body', 0))));
test('moving a container checks what is inside it', () => expect((edits.move(prog([loop('l', []), loop('m', [loop('k', [])])]), 'm', const BodyTarget('l', 'body', 0)) as Refused).reason, EditRefusal.tooDeep));
test('conditions do not count toward the limit', () {
  final limited = ProgramEdits(fakeSpecs, limits: const EditLimits(maxBlocks: 1));
  final p = ok(limited.insert(prog([choose('c')]), const Node(id: 'y', type: 'x.yes'), const InputTarget('c', 'condition')));
  expect((limited.insert(p, act('a'), const BodyTarget(null, mainBody, 1)) as Refused).reason, EditRefusal.tooManyBlocks);
});
test('a statement cannot go into a condition slot', () => expect((edits.insert(prog([choose('c')]), act('a'), const InputTarget('c', 'condition')) as Refused).reason, EditRefusal.wrongKind));
test('moving onto a filled slot swaps the conditions', () {
  final p = ok(edits.move(prog([choose('c', condition: yes('y')), choose('d', condition: no('n'))]), 'y', const InputTarget('d', 'condition')));
  expect([p.find('c')!.inputs['condition']!.id, p.find('d')!.inputs['condition']!.id], ['n', 'y']);
});
test('duplicate gives every copied block a new id', () { final p = prog([loop('n1', [act('n2')])]); expect(ids(ok(edits.duplicate(p, 'n1', IdSource.after(p)))), ['n1', 'n2', 'n3', 'n4']); });
test('count outside 2–9 is refused', () => expect((edits.setField(prog([loop('l', [])]), 'l', 'count', 10) as Refused).reason, EditRefusal.badValue));
test('a new edit clears redo', () { final h = EditHistory(prog([]))..push(prog([act('a')]))..undo()..push(prog([act('b')])); expect(h.canRedo, isFalse); });
test('history keeps 100 steps', () { final h = EditHistory(prog([])); for (var i = 0; i < 150; i++) { h.push(prog([act('$i')])); } var n = 0; while (h.canUndo) { h.undo(); n++; } expect(n, 100); });
```

Tap-target tests, with program `[a, l[b], c]` where `l` is a loop:

| Call | Expected |
|---|---|
| `addTarget(p, null)` | end of main, index 3 |
| `addTarget(p, 'a')` | main, index 1 |
| `addTarget(p, 'l')` | `BodyTarget('l','body',1)` |
| `stepUp(p, 'c')` | `BodyTarget('l','body',1)` |
| `stepUp(p, 'b')` | main, index 1 |
| `stepDown(p, 'a')` | `BodyTarget('l','body',0)` |
| `stepDown(p, 'b')` | main, index 2 |
| `stepUp(p, 'a')`, `stepDown(p, 'c')` | `null` |

Add: the first block of Else steps up to the end of Then; a loop next to a depth-2 loop swaps instead of entering; a selected condition adds after its own If.

- [x] **Step 3:** Run `dart test`. Expected: fails to compile.
- [x] **Step 4:** Implement. Build `move` as remove, corrected index, insert, then one limits check on the result.
- [x] **Step 5:** Run `dart test`. Expected: all pass.
- [x] **Step 6:** `git add -A && git commit -m "feat(program_model): add block specs, edits and history"`

### Task 5: Validation

**Files:**
- Create: `packages/program_model/lib/src/validation/{allowed_blocks,validator}.dart`
- Test: `packages/program_model/test/validator_test.dart`

**Interfaces:**
- Produces:

```dart
final class AllowedBlocks {
  const AllowedBlocks(this.types, {this.choices = const {}});
  final Set<String> types;
  final Map<String, Map<String, List<Object>>> choices;     // type → field → allowed values
  bool allows(Node node);
}
enum IssueKind { emptyProgram, emptyCondition, notAllowed, unknownBlock, badField, wrongKind }
final class ProgramIssue { const ProgramIssue(this.kind, [this.nodeId]); }
List<ProgramIssue> validateProgram(Program p, SpecRegistry specs, {AllowedBlocks? allowed});   // in reading order
```

- [x] **Step 1: Write the failing tests:** an empty program gives exactly `[ProgramIssue(emptyProgram)]`; a `choose` without a condition gives `emptyCondition` with its id; two problems come back in reading order; type `x.gone` gives `unknownBlock`; `count: 12` gives `badField`; `AllowedBlocks({'x.act'})` flags a loop; `choices: {'x.turn': {'direction': ['ahead']}}` flags `direction: left`; an empty loop body gives no issue.
- [x] **Step 2:** Run. Expected: fails to compile. **Step 3:** Implement. **Step 4:** Run. Expected: all pass.
- [x] **Step 5:** `git add -A && git commit -m "feat(program_model): add validation"`

### Task 6: Python view

**Files:**
- Create: `packages/program_model/lib/src/code_view/{code_writer,code_view}.dart`
- Test: `packages/program_model/test/code_view_test.dart`

**Interfaces:**
- Produces:

```dart
enum CodeRole { head, otherwise, emptyBody }
final class CodeLine { const CodeLine(this.text, {required this.indent, required this.nodeId, this.role = CodeRole.head}); }   // indent in levels
abstract interface class CodeEmitter { void emit(Node node, CodeWriter out); }
abstract interface class CodeWriter {
  void line(String text, {CodeRole role = CodeRole.head});
  void expression(String text);       // value blocks call this
  String input(String name);          // "___" when the slot is empty
  void body(String name);             // indents; writes "pass" with role emptyBody when empty
}
List<CodeLine> codeView(Program p, Map<String, CodeEmitter> emitters);
String codeText(List<CodeLine> lines);  // four spaces per level
```

- [x] **Step 1: Write the failing test** with three small emitters defined in the test. Input: a loop holding a `choose` with an empty condition, an action in `then`, and an empty `else`.

```dart
expect(codeText(lines), 'for step in range(3):\n    if ___:\n        act()\n    else:\n        pass');
expect(lines.map((l) => (l.nodeId, l.role)), [('l', CodeRole.head), ('c', CodeRole.head), ('a', CodeRole.head), ('c', CodeRole.otherwise), ('c', CodeRole.emptyBody)]);
```

- [x] **Step 2:** Run. Expected: fails to compile. **Step 3:** Implement. **Step 4:** Run. Expected: pass.
- [x] **Step 5:** `git add -A && git commit -m "feat(program_model): add code view"`

### Task 7: Execution engine

**Files:**
- Create: `packages/execution_engine/lib/src/{values/value,world_port/world_port,events/execution_event,frames/frame,frames/outcome,execution}.dart`
- Test: `packages/execution_engine/test/execution_test.dart`, `test/support/line_world.dart`

**Interfaces:**
- Consumes: `Program`, `Node`.
- Produces:

```dart
sealed class Value {}  final class BoolValue extends Value { const BoolValue(this.isTrue); final bool isTrue; }
extension Truth on Value? { bool get isTrue; }             // false for null
abstract class WorldCommand { const WorldCommand(); }      abstract class WorldQuery { const WorldQuery(); }
sealed class CommandResult {}  final class CommandOk …  final class CommandFailed … { final String reason; }
abstract interface class WorldPort { CommandResult perform(WorldCommand c); Value query(WorldQuery q); }

final class Frame { final Node node; int stage = 0; Value? received; final Map<String, Value> locals = {}; }
sealed class Outcome {}   // Perform(command) Ask(question) Evaluate(inputName) RunBody(bodyName) Done([value])
abstract interface class BlockExecutor { Outcome resume(Frame frame); }

sealed class ExecutionEvent {}
// BlockStarted(nodeId) ConditionChecked(nodeId, bool result) WorldChanged(nodeId, WorldCommand command)
// ProgramFinished() ProgramFailed(String reason, String nodeId)
abstract final class EngineFailure { static const tooManySteps = 'too_many_steps', internalError = 'internal_error'; }
enum ExecutionStatus { ready, running, finished, failed }
final class Execution {
  Execution(Program program, {required Map<String, BlockExecutor> executors, required WorldPort world, int resumeLimit = 2000});
  ExecutionStatus get status;  int get resumeCount;  List<ExecutionEvent> step();
}
```

**The step rule.** `docs/content/checks/engine_trace.py` is a working model; run it to see exact events. If it and the engine disagree, the engine and `execution_test.dart` are right: the model still joins an empty block with the next block's check in one step.

1. Keep one stack of block frames and body positions. Never use nested Dart calls for nested blocks.
2. One `step()` begins with one visible thing: starting a statement, or checking a condition again.
3. Starting a statement also does its first `Perform` or `Evaluate`, so Move starts and moves in one step.
4. `Evaluate` pushes a frame for the condition block, runs it to `Done(value)`, stores the value in the parent's `received`, and emits `ConditionChecked` with the *parent's* id.
5. `Ask` from any block is hidden: store the answer in that frame's `received`, emit nothing, continue.
6. After the visible thing, look ahead through hidden work. If only the end remains, emit `ProgramFinished` in the same step.
7. Every `resume` call counts. Call 2,001 fails with `tooManySteps`.
8. An exception from an executor becomes `ProgramFailed(internalError, nodeId)`. After finishing or failing, `step()` returns `[]`.

- [x] **Step 1: Write `LineWorld`**, a row such as `'SB.'` with commands `Go`, `Fix` and questions `Broken`, `Clear`, and test executors `act`, `loop`, `choose`, `whileClear` and `jump` (asks `Clear`, then performs `Go` only if true).

- [x] **Step 2: Write the failing tests**

| Test | Program and world | Expected |
|---|---|---|
| order | go `a`, go `b`; `S.D` | `[[start a, changed a], [start b, changed b, finished]]` |
| empty program | none | `[[finished]]` |
| empty loop | loop ×9, no body | `[[start l, finished]]`, `resumeCount` 10 |
| failure stops | go, fix, fix; `SB` | step 3 is `[start, failed('nothing_to_repair')]`; status `failed`; next step `[]` |
| condition false | `choose` with Else; not broken | Else runs; `ConditionChecked(c, false)` |
| `while` works without engine changes | while clear: go; `S..` | 5 steps; the last is `[checked w false, finished]` |
| endless loop | while always true, empty body | 500 steps; last ends `failed('too_many_steps')`; `resumeCount` 2001 |
| statement asks | jump, jump; `S.` | `[[start, changed], [start, finished]]` |
| crash in a block | executor throws | `failed('internal_error', id)`; no exception escapes |
| deep nesting | 500 nested loops made in code | finishes or reaches the limit; no stack overflow |

- [x] **Step 3:** Run `dart test`. Expected: fails to compile.
- [x] **Step 4:** Implement the step rule.
- [x] **Step 5:** Run `dart test`. Expected: all pass.
- [x] **Step 6:** `git add -A && git commit -m "feat(execution_engine): add step-by-step engine"`

### Task 8: Robot world

**Files:**
- Create: `packages/robot_world/lib/src/{facing,room_map,robot_world,robot_language}.dart`
- Test: `packages/robot_world/test/{room_map,robot_world}_test.dart`

**Interfaces:**
- Consumes: `WorldPort`, `WorldCommand`, `WorldQuery`, `CommandResult`, `BoolValue`.
- Produces:

```dart
typedef Tile = ({int x, int y});                      // (0, 0) is top left
enum Facing { north, east, south, west; Facing get toLeft; Facing get toRight; Tile from(Tile t); }
final class RoomMap {
  factory RoomMap.parse(List<String> rows, Facing facing);   // throws FormatException
  int get width, height;  Tile get start;  Tile? get dock;  Set<Tile> get broken;  Facing get facing;  bool isWall(Tile t);  // outside = wall
}
final class RobotWorld implements WorldPort {
  RobotWorld(this.map);
  Tile get position;  Facing get facing;  Set<Tile> get broken, fixed;
}
enum TurnDirection { left, right }   enum PathDirection { ahead, left, right }
// commands: MoveForward() Turn(TurnDirection) Repair()     questions: IsPathClear(PathDirection) IsOnBroken()
abstract final class RobotFailure { static const bumped = 'bumped', nothingToRepair = 'nothing_to_repair'; }
```

- [x] **Step 1: Write the failing tests:** `parse(['S.D'], east)` has start `(0,0)`, dock `(2,0)`; a map without `D` is allowed; uneven rows, no `S`, two `S`, two `D` and letter `X` each throw `FormatException`; moving into `#` or off the edge gives `bumped` and leaves the position unchanged; from north, `left` gives west and `right` gives east; repairing moves a tile from `broken` to `fixed`, and repairing it again gives `nothing_to_repair`; on `['S.', '#.']` facing east, ahead is clear, left and right are not; a question changes nothing; an unknown command throws `ArgumentError`.
- [x] **Step 2:** Run. Expected: fails to compile. **Step 3:** Implement. **Step 4:** Run. Expected: all pass.
- [x] **Step 5:** `git add -A && git commit -m "feat(robot_world): add rooms and robot rules"`

### Task 9: The eight blocks

**Files:**
- Create: `packages/block_packs/lib/src/{block_pack,core/core_pack,robot/robot_pack}.dart`
- Test: `packages/block_packs/test/{library,python,behaviour}_test.dart`

**Interfaces:**
- Consumes: Tasks 4, 6, 7, 8.
- Produces:

```dart
final class BlockDefinition { const BlockDefinition({required this.spec, required this.executor, required this.emitter}); }
final class BlockPack { const BlockPack(this.name, this.blocks); final List<BlockDefinition> blocks; }
final class BlockLibrary {
  BlockLibrary(List<BlockPack> packs);                // throws ArgumentError if a type appears twice
  SpecRegistry get specs;  Map<String, BlockExecutor> get executors;  Map<String, CodeEmitter> get emitters;
}
final BlockPack corePack, robotPack;                        // core.repeat/if/if_else; robot.move/turn/repair/path_clear/on_broken
final mvpLibrary = BlockLibrary([corePack, robotPack]);
```

Categories: `motion` (move, turn), `action` (repair), `loop` (repeat), `decision` (if, if_else, both conditions). `turn` defaults to `right`, `path_clear` to `ahead`, `count` to 3.

- [x] **Step 1: Write the failing tests**

```dart
test('there are exactly eight blocks', () => expect(mvpLibrary.specs.all.map((s) => s.type).toSet(), {'robot.move', 'robot.turn', 'robot.repair', 'core.repeat', 'core.if', 'core.if_else', 'robot.path_clear', 'robot.on_broken'}));
test('every block can run and be shown as Python', () { for (final s in mvpLibrary.specs.all) { expect(mvpLibrary.executors, contains(s.type)); expect(mvpLibrary.emitters, contains(s.type)); } });
```

- `python_test`: a program using all eight blocks gives exactly the Python in spec section 5.1, including `turn_left`, `path_left()`, `path_right()` and `pass`.
- `behaviour_test`: load `docs/content/levels/w1_l08.json` and run its solution.

| Room | Steps | `resumeCount` | First four steps | Last step |
|---|---|---|---|---|
| `SB.B..D` | 15 | 49 | `[start n1]`, `[start n2, changed n2]`, `[start n3, checked n3 true]`, `[start n5, changed n5]` | `[start n3, checked n3 false, finished]` |
| `S.B.BBD` | 16 | 52 | `[start n1]`, `[start n2, changed n2]`, `[start n3, checked n3 false]`, `[start n2, changed n2]` | same |

- [x] **Step 2:** Run. Expected: fails to compile. **Step 3:** Implement; `corePack` must not import `robot_world`. **Step 4:** Run. Expected: all pass.
- [x] **Step 5:** `git add -A && git commit -m "feat(block_packs): add the eight MVP blocks"`

### Task 10: Level format

**Files:**
- Create: `packages/level_kit/lib/src/format/{level,level_reader,level_text}.dart`, `lib/src/hints/hint_visual.dart`
- Test: `packages/level_kit/test/level_reader_test.dart`

**Interfaces:**
- Produces:

```dart
enum TaskType { build, debug, reorder, predict }     enum Goal { allRepaired, atDock }
final class PaletteEntry { final String type; final Map<String, List<Object>> allow; }
final class Level {
  final String id, concept, textKey;  final TaskType task;  final List<RoomMap> rooms;  final List<Goal> goals;
  final List<PaletteEntry> palette;  final int? maxBlocks, tidyBlocks;  final Program starter;  final Program? solution;
  final List<HintVisual?> hints;  final List<PredictRound> rounds;
  AllowedBlocks get allowed;                          // palette plus every type in the starter
  bool get canDelete, canDuplicate;                   // false for reorder
}
final class RobotPose { final Tile tile; final Facing facing; }
final class PredictRound { final Program program; final Tile answer; final RobotPose hintAt; }
sealed class HintVisual {}   // ExampleHint(Program) HighlightHint(nodeId) PlaceHint(List<PlaceMove>) RobotAtHint()
typedef PlaceMove = ({String nodeId, BodyTarget to});
Level levelFromJson(Map<String, Object?> json, SpecRegistry specs);   // throws LevelFormatException(levelId, message)
final class LevelText { final String title, story, learned; final List<String> hints; }
Map<String, LevelText> levelTextsFromJson(Map<String, Object?> json);
```

- [x] **Step 1: Write the failing tests:** all ten files in `docs/content/levels` load; level 9 allows `path_clear` with `ahead` and refuses `left`; level 7 allows its starter's blocks although its palette is empty, and `canDelete` is false; level 6 has three rounds with hint positions (2,1) south, (1,1) south, (1,1) east. Rejected with `LevelFormatException`: unknown block in the palette, unknown goal, unknown task, no rooms, a predict level without rounds, `highlight` naming a missing block, any number of hints except three.
- [x] **Step 2:** Run. Expected: fails to compile. **Step 3:** Implement. **Step 4:** Run. Expected: all pass.
- [x] **Step 5:** `git add -A && git commit -m "feat(level_kit): read level files"`

### Task 11: Playing a level

**Files:**
- Create: `packages/level_kit/lib/src/goals/level_failure.dart`, `lib/src/tasks/{level_runner,predict_session}.dart`, `lib/src/hints/hint_tracker.dart`
- Test: `packages/level_kit/test/{level_runner,predict_session,hint_tracker}_test.dart`

**Interfaces:**
- Consumes: Tasks 7, 8, 10.
- Produces:

```dart
sealed class LevelEvent {}   // EngineEvent(ExecutionEvent) RoomPassed(int) RoomOpened(int) LevelSolved() LevelFailed(LevelFailure)
enum FailureMessage { tooManySteps, internalError, otherRoom, bumped, nothingToRepair, repairsLeft, notAtDock }
final class LevelFailure { final FailureMessage message; final int room; final int? repairsLeft; final String? nodeId; }   // room counts from 0
final class LevelRunner {
  LevelRunner({required Level level, required Program program, required Map<String, BlockExecutor> executors});
  int get roomIndex;  RobotWorld get world;  bool get isOver;  List<LevelEvent> step();
}
final class PredictSession { PredictSession(Level level); PredictRound get current; int get number, total; bool get isComplete; bool answer(Tile t); }
final class HintTracker {
  HintTracker({this.shown = 0});
  int get shown;  bool get glows;  bool get canSkip;  void recordFailure();  void showNext();
}
```

- [x] **Step 1: Write the failing tests**

| Test | Expected |
|---|---|
| level 8 solution | 32 steps: 15 for room 1 ending with `RoomPassed(0)`, one `[RoomOpened(1)]`, 16 for room 2 ending with `RoomPassed(1), LevelSolved()` |
| each room starts fresh | after `RoomOpened(1)`, the world is at that room's start with all machines broken |
| level 8, only correct in room 1 | `message` is `otherRoom`, `room` is 1, `nodeId` is the failing block |
| level 8, fails in room 1 | the real reason; room 2 never opens |
| repairs left and not at the dock | `repairsLeft`, with the number left |
| everything repaired, wrong tile | `notAtDock` |
| endless loop in room 2 | `tooManySteps`, not `otherRoom` |
| predict: wrong, right, right, then right | order A, B, C, A; `number` shows 1, 1, 2, 3; then complete |
| hints glow | after two failures and none opened; stops after opening one |
| skip | false with three hints shown; true after one more failure |

- [x] **Step 2:** Run. Expected: fails to compile. **Step 3:** Implement. **Step 4:** Run. Expected: all pass.
- [x] **Step 5:** `git add -A && git commit -m "feat(level_kit): play rooms, predict rounds and hints"`

### Task 12: The ten levels and their automatic tests

**Files:**
- Create: `app/assets/levels/world_1/*.json`, `app/assets/levels/text/{en,ar}.json` (copied from `docs/content`)
- Create: `packages/level_kit/test/world_1_test.dart`, `test/support/shorter_search.dart`

**Interfaces:**
- Consumes: everything in M1. The test reads `../../app/assets/levels/`.
- Produces: `bool existsShorterSolution(Level level, BlockLibrary library)`

- [x] **Step 1: Copy the files.** From now on, `app/assets/levels` is the only source. Delete `docs/content/levels`, the two level text files and `docs/content/checks/build_levels.py`, which would recreate them, and point the tests from Tasks 9 and 10 at the new place.
- [x] **Step 2: Write tests for every level**

- The solution passes every room, uses only allowed blocks, obeys `maxBlocks` and depth 3, and has no validation issue.
- The starter does not already solve the level.
- `tidyBlocks` equals the number of statements in the solution, and `existsShorterSolution` is false. Levels 6 and 7 have no tidy number.
- Every predict answer and `hintAt` is what the engine gives.
- Every example hint is a valid tree. After `PlaceHint` on level 7, from the starter *and* from ten shuffled orders, the first two blocks in the loop are Move, Turn right.
- Levels 8 and 9 have no solution without a condition: search all Move/Repair lists up to 11 blocks for level 8, and Move/Turn lists up to 9 for level 9.
- Both text files have the same ten ids, three hints each, and no empty text.

- [x] **Step 3: Implement the search** as in `docs/content/checks/minimal.py`: list every program smaller than the tidy number from the palette, with counts 2–9 and conditions from the palette, and stop at the first that passes all rooms. Level 10 tries about one million programs. Tag it `slow`; `tool/check.sh` runs it, and `dart test -x slow` skips it.
- [x] **Step 4:** Run `dart test`. Expected: all pass, and no shorter solution for levels 1–5 and 8–10.
- [x] **Step 5:** Run `tool/check.sh`. Expected: no issues, all tests pass.
- [x] **Step 6:** `git add -A && git commit -m "feat: add the ten levels and prove they can be solved"`

**M1 finish line:** all ten levels pass their automatic tests, with no screens.

---

# Part B: later milestones

Each task below is expanded into steps before its milestone starts. Names here are fixed, so tasks can be planned against each other.

# M2. Editor

**Finish line:** every level's solution can be built by touch, in both reading directions.

**Tasks 13–16 were approved on 2026-12-23.** They do not depend on the drag test, so they are built before the M0 gate passes. Task 17 must wait for the gate.

**Checked in a throwaway copy on 2026-12-23:** the two `.arb` files generate without errors and pass `dart format`; `[token]` text survives generation; a French phone gets English and an `ar_EG` phone gets Arabic, right to left; `packages/game_scene/assets/art/icons.json` loads from both the package's tests and the app's tests; all five typefaces are installed on this computer.

**Who owns what in M2**

| Package | Owns |
|---|---|
| `game_scene` | Reading and painting our vector art. Knows no block and no text |
| `block_editor` | Controller, block drawing, palette, pickers. Knows no block type names, no translations and no `game_scene` |
| `app` | Translations, digit style, colours, fonts, and how each of the eight blocks looks. Joins the other two |

**Situations to cover in M2, most likely first**

1. The run starts while a picker is open: the picker's choice is ignored. (Task 16)
2. Undo removes the selected block: nothing is selected and nothing crashes. (Task 14)
3. The language changes in the middle of editing: the program, selection and undo stay. (Task 16)
4. System text is at 200%: labels wrap and no control disappears. (Tasks 15 and 16)
5. A level does not allow a setting's default value: a new block starts with the first allowed value. (Task 14)

### Task 13: Text, digits, fonts and icons

**Files:**
- Create: `app/l10n.yaml`, `app/lib/l10n/app_{en,ar}.arb`, `app/lib/theme/{app_colors,app_theme,number_style,font_licences}.dart`, `app/assets/fonts/`, `app/assets/fonts/licences/`
- Create: `packages/game_scene/assets/art/{icons,pictures}.json`, `packages/game_scene/lib/src/art/{vector_art,vector_painter}.dart`, `packages/block_editor/lib/src/theme/label_parts.dart`
- Modify: `app/pubspec.yaml`, `app/lib/main.dart`, `packages/game_scene/pubspec.yaml`, `packages/block_editor/pubspec.yaml`, both package library files
- Test: `app/test/{texts,number_style,theme}_test.dart`, `app/test/flutter_test_config.dart`, `packages/game_scene/test/vector_art_test.dart`, `packages/block_editor/test/label_parts_test.dart`

**Interfaces:**
- Consumes: `docs/content/`.
- Produces:

```dart
// app: generated class AppText, used as AppText.of(context)
enum NumberStyle { western, arabic }
String showDigits(String text, NumberStyle style);                         // changes 0-9 only
String fill(String text, Map<String, Object> values, NumberStyle style);   // throws ArgumentError if a [token] has no value
class NumberStyleScope extends InheritedWidget { static NumberStyle of(BuildContext context); }   // western when there is no scope
abstract final class AppColors { /* constants, table below */ }
ThemeData appTheme(Locale locale);
void registerFontLicences();

// block_editor
sealed class LabelPart {}
final class TextPart extends LabelPart { final String text; }
final class TokenPart extends LabelPart { final String name; }
List<LabelPart> splitLabel(String label);

// game_scene
final class VectorArt { static Future<VectorArt> load(AssetBundle bundle); Set<String> get iconNames, pictureNames; }
class VectorIcon extends StatelessWidget { const VectorIcon(this.art, this.name, {required this.color, this.size = 24}); }
class VectorPicture extends StatelessWidget { const VectorPicture(this.art, this.name, {required this.size}); }
```

**Decisions:**
- `splitLabel` lives in `block_editor`, because the editor turns tokens into controls and may not import the app.
- `app/l10n.yaml`:

```yaml
arb-dir: lib/l10n
template-arb-file: app_en.arb
output-localization-file: app_text.dart
output-class: AppText
preferred-supported-locales: [en]
nullable-getter: false
format: true
```

- Add `generate: true` under `flutter:` in `app/pubspec.yaml`. Commit the generated files, so analysis works on a fresh checkout.
- An unknown art name throws `ArgumentError`. Icons in `{back, next, out, undo, redo, sound, calm}` mirror when the reading direction is right to left, as in the approved Arabic screens. All other icons and all pictures never mirror.
- Colours, from the approved screens: ink `14204A`, soft `53608A`, cobalt `2348BD`, deep `1A368F`, floor `DCE6FB`, bench `EDF2FC`, line `D3DDF2`, marigold `FFB31F`, amber `D98A00`, coral `EF5A43`, mint `2FC7A0`, binBackground `FDE3DE`. Block colour and its darker edge: motion `2D5BE3`/`1D3FA8`, action `C93A22`/`942614`, loop `0B7A64`/`065444`, decision `7A3CC2`/`56268E`.
- Font files. All of them are on this computer. Do not convert or rename them:

| Family | Weights | From `/usr/share/fonts/` |
|---|---|---|
| Red Hat Display | 800, 900 | `redhat/RedHatDisplay-{ExtraBold,Black}.otf` |
| Red Hat Text | 500, 600, 700 | `redhat/RedHatText-{Medium,SemiBold,Bold}.otf` |
| Adwaita Mono | 400 | `adwaita-mono-fonts/AdwaitaMono-Regular.ttf` |
| Droid Arabic Kufi | 700 | `google-droid-sans-fonts/DroidKufi-Bold.ttf` |
| Noto Sans Arabic UI | 500, 600, 700 | `google-noto/NotoSansArabicUI-{Medium,SemiBold,Bold}.ttf` |

- Licence texts come from `/usr/share/licenses/{redhat-display-fonts,redhat-text-fonts,adwaita-mono-fonts,google-droid-sans-fonts}/`. Noto's package installs no licence file, so use the OFL 1.1 text with the copyright line stored in the font file.
- Text sizes: titles Red Hat Display 800, 20; body Red Hat Text 500, 16; labels and buttons 600 or 700, 16. Line height 1.35 in English and 1.5 in Arabic. Arabic has no letter-spacing.
- `flutter_test_config.dart` loads the real fonts with `FontLoader`, so app pictures show real letters.

- [x] **Step 1: Copy the content.** Copy the `.arb`, art, font and licence files. Declare `assets/art/` in `game_scene`, and the fonts and `assets/fonts/licences/` in the app. Add `material_ui: ^1.1.0` to `block_editor`, plus `level_kit: any` under its `dev_dependencies` for tests. Run `flutter pub get`. Expected: `app/lib/l10n/app_text.dart` exists.

- [x] **Step 2: Write the failing tests**

```dart
// block_editor/test/label_parts_test.dart. Give TextPart and TokenPart value equality.
test('a token in the middle', () => expect(splitLabel('Repeat [count] times'), const [TextPart('Repeat '), TokenPart('count'), TextPart(' times')]));
test('a token at the end', () => expect(splitLabel('كرّر [count]'), const [TextPart('كرّر '), TokenPart('count')]));
test('no token', () => expect(splitLabel('Repair'), const [TextPart('Repair')]));

// app/test/number_style_test.dart
test('Arabic digits', () => expect(showDigits('المستويين 8 و9', NumberStyle.arabic), 'المستويين ٨ و٩'));
test('western digits stay', () => expect(showDigits('Level 10', NumberStyle.western), 'Level 10'));
test('fill replaces every token', () => expect(fill('Hint [n] of [total]', {'n': 1, 'total': 3}, NumberStyle.western), 'Hint 1 of 3'));
test('fill uses the digit style', () => expect(fill('الغرفة [n]', {'n': 2}, NumberStyle.arabic), 'الغرفة ٢'));
test('a missing value is an error', () => expect(() => fill('Level [n]', {}, NumberStyle.western), throwsArgumentError));
```

`texts_test.dart` sets the phone's language with `tester.platformDispatcher.localesTestValue` and pumps `RoboFixApp`:

| Test | Expected |
|---|---|
| Phone set to `fr_FR` | `AppText.of(context).run` is `Run`, left to right |
| Phone set to `ar_EG` | `تشغيل`, right to left |
| Both `.arb` files | same keys; each key has the same set of `[tokens]` |
| Arabic `blockRepeat(2)` and `chipRepeat(2)` | `كرّر [count]` and `مرتين` |
| Arabic `blockRepeat(n)` and `chipRepeat(n)`, n = 3 to 9 | `كرّر [count] مرات` and `[n]` |

`theme_test.dart`: every font family named in the theme is declared in `pubspec.yaml`; `LicenseRegistry.licenses` contains an entry for each of the five families after `registerFontLicences()`.

`vector_art_test.dart`: 32 icon names and 5 picture names load; `VectorIcon` with an unknown name throws `ArgumentError`; one golden picture shows all icons in both directions, and one shows the five pictures.

- [x] **Step 3:** Run `flutter test` in the three folders. Expected: fails to compile.
- [x] **Step 4:** Implement `label_parts.dart`, `number_style.dart`, `app_colors.dart`, `app_theme.dart` and `font_licences.dart`.
- [x] **Step 5:** Implement the art. Read the JSON once into `Path` objects. Commands are `M`, `L`, `C` and `Z` with absolute numbers. An icon has `path`, `filled` and `width` with round caps and joins. A picture has a `box` and `shapes`, each with `fill`, `stroke`, `width`, `cap` and `join`.
- [x] **Step 6:** Connect `RoboFixApp`: `localizationsDelegates` and `supportedLocales` from `AppText`, `appTheme`, `registerFontLicences()` in `main`, and the title from `AppText.appTitle`.
- [x] **Step 7:** Run `flutter test --update-goldens` once in `game_scene`. Open the two pictures beside the approved screens and compare every icon. Fix any difference before continuing.
- [x] **Step 8:** Run `tool/check.sh`. Expected: `All checks passed.`
- [x] **Step 9:** Commit `feat: add texts, digits, fonts and vector art`.

### Task 14: Editor controller

**Files:**
- Create: `packages/block_editor/lib/src/controller/editor_controller.dart`
- Modify: `packages/block_editor/lib/block_editor.dart`
- Test: `packages/block_editor/test/controller_test.dart`, `test/support/levels.dart`

**Interfaces:**
- Consumes: Task 4 (`ProgramEdits`, `EditHistory`, `IdSource`, `addTarget`, `stepUp`, `stepDown`), `AllowedBlocks`.
- Produces:

```dart
class EditorController extends ChangeNotifier {
  EditorController({required this.specs, required this.starter, required this.allowed, required List<String> palette, Program? program,
      int? maxBlocks, this.canDelete = true, this.canDuplicate = true});   // program: unfinished work, otherwise the starter

  Program get program;
  List<String> get palette;               // the statement types the level offers, in the level's order
  String? get selectedId, activeId, problemId;
  bool get isLocked, canUndo, canRedo, canMoveUp, canMoveDown;
  EditRefusal? get refusal;               // why the last edit was refused; cleared by the next successful edit or selection

  void select(String? id);                // an unknown id selects nothing
  void lock();
  void unlock();                          // also clears activeId
  void showActive(String? id);            // the block that is running
  void showProblem(String? id);           // cleared by the next successful edit

  void addFromPalette(String type);
  void applyMoves(List<({String nodeId, BodyTarget to})> moves);
  void moveSelectedUp();
  void moveSelectedDown();
  void duplicateSelected();
  void deleteSelected();
  void delete(String nodeId);
  void setField(String nodeId, String name, Object value);
  void cycleChoice(String nodeId, String name);
  void setCondition(String nodeId, String inputName, Node condition);   // the condition gets a new id
  void undo();
  void redo();
  void startOver();

  List<Object> allowedValues(String type, FieldSpec field);             // in the order of the specification
  List<Node> conditionsFor(String nodeId, String inputName);            // one ready-made node for each allowed choice
}
```

**Decisions:**
- The constructor takes plain values and not a `Level`, because `block_editor` may not import `level_kit`.
- `palette` is separate from `allowed`. In level 7 the starter's blocks are allowed but none is offered, so nothing may be added. The controller keeps only statement types in `palette`, and `addFromPalette` ignores any other type.
- Ids always come from `IdSource.after(program, reserved: <ids of the starter>)`. Otherwise a deleted starter block's id is used again, and the level 4 hint outlines the wrong block.
- While locked, every edit, undo, redo and `startOver` does nothing and sets no refusal. Selecting also does nothing.
- After a new block or a copy, that block is selected. After any change, a selected block that no longer exists is deselected.
- `applyMoves` works through the list on a copy. If one move is refused, nothing changes. Otherwise it is one undo step.
- `deleteSelected`, `delete` and `duplicateSelected` do nothing when the level forbids them.
- `conditionsFor` lists, in the level's order, allowed value blocks whose `gives` fits the slot. A block with a `ChoiceField` gives one entry per allowed choice.
- `isDragging` is added in Task 17, where it is first needed.

- [x] **Step 1: Write the test helper.** `loadLevel(int)` reads the real level files as `level_kit/test/support/levels.dart` does. `controllerFor(Level level)` builds a controller from its starter, `allowed`, palette types, `maxBlocks`, `canDelete` and `canDuplicate`. `python(Program)` returns `codeText(codeView(program, mvpLibrary.emitters))`; comparing Python text compares programs without their ids.

- [x] **Step 2: Write the failing tests**

```dart
test('Repeat then Move puts Move inside', () {
  final c = controllerFor(loadLevel(5))..addFromPalette('core.repeat')..addFromPalette('robot.move');
  expect(python(c.program), 'for step in range(3):\n    robot.move()');
});
test('a refused edit changes nothing and says why', () {
  final c = controllerFor(loadLevel(5));                       // room for 3 blocks
  for (var i = 0; i < 3; i++) { c.addFromPalette('robot.move'); }
  final before = c.program;
  c.addFromPalette('robot.move');
  expect(c.program, before);
  expect(c.refusal, EditRefusal.tooManyBlocks);
});
test('start over can be undone', () {
  final c = controllerFor(loadLevel(4));
  c..select(c.program.body.first.id)..deleteSelected();
  final edited = c.program;
  c.startOver();
  expect(c.program, loadLevel(4).starter);
  c.undo();
  expect(c.program, edited);
});
test('a deleted starter id is never used again', () {
  final c = controllerFor(loadLevel(4));
  final starterIds = {for (final node in loadLevel(4).starter.allNodes) node.id};
  c..select(c.program.body.last.id)..deleteSelected()..addFromPalette('robot.move');
  expect(starterIds, isNot(contains(c.selectedId)));
});
test('undo that removes the selected block deselects it', () {
  final c = controllerFor(loadLevel(1))..addFromPalette('robot.move')..undo();
  expect(c.selectedId, isNull);
});
test('level 9 offers only one condition', () {
  final c = controllerFor(loadLevel(9))..addFromPalette('core.if_else');
  expect(c.conditionsFor(c.selectedId!, 'condition').map((n) => (n.type, n.fields['direction'])), [('robot.path_clear', 'ahead')]);
});
```

| Also test | Expected |
|---|---|
| Every edit method while locked | same program, same undo state, `refusal` null |
| `cycleChoice` on a new Turn | right, then left, then right |
| `cycleChoice` where one value is allowed | no change and no undo step |
| A type whose default value is not allowed | new block has the first allowed value |
| `applyMoves` with a valid move, then one into itself | no change, `refusal` is `intoItself` |
| `applyMoves` with two valid moves, then one `undo` | the program from before both |
| Level 7: `deleteSelected`, `delete`, `duplicateSelected`, `addFromPalette('robot.move')` | no change; `palette` is empty |
| Level 10's `palette` | move, turn, repair, repeat, if, if/else; no conditions |
| `duplicateSelected` on a loop | the copy is selected |
| `setCondition` on a filled slot | replaced; its id is new |
| `showProblem`, then an edit | `problemId` is null |
| `canMoveUp` on the first block, `canMoveDown` on the last | false |
| Any successful edit | listeners are called exactly once |

- [x] **Step 3:** Run `flutter test` in `packages/block_editor`. Expected: fails to compile.
- [x] **Step 4:** Implement. Send every edit through one private method that checks the lock, handles `Edited` and `Refused`, pushes to the history, repairs the selection and notifies once.
- [x] **Step 5:** Run `tool/check.sh`. Expected: `All checks passed.`
- [x] **Step 6:** Commit `feat(block_editor): add the editor controller`.

### Task 15: Drawing blocks

**Files:**
- Create: `packages/block_editor/lib/src/theme/{block_appearance,editor_theme}.dart`, `lib/src/program_view/{program_view,block_view,block_label,block_body}.dart`
- Create: `app/lib/blocks/block_appearances.dart`, `app/lib/theme/app_editor_theme.dart`
- Test: `packages/block_editor/test/program_view_test.dart`, `test/support/fake_theme.dart`, `app/test/{block_appearances,program_picture}_test.dart`

**Interfaces:**
- Consumes: Tasks 13 and 14.
- Produces:

```dart
final class BlockAppearance {
  const BlockAppearance({required this.color, required this.edgeColor, required this.icon, required this.label,
      required this.paletteLabel, required this.meaning, this.chipText, this.bodyLabel});
  final Color color, edgeColor;
  final Widget Function(Node? node, Color color, double size) icon;             // null: the palette tile
  final String Function(BuildContext context, Node node) label;                 // may contain [field] and [input] tokens
  final String Function(BuildContext context) paletteLabel;
  final String Function(BuildContext context, Node node, CodeRole role) meaning;
  final String Function(BuildContext context, Node node, String field)? chipText;   // "3" or «مرتين»
  final String? Function(BuildContext context, String body)? bodyLabel;             // "Else"
}

enum EditorIcon { grip, bin, copy, up, down }
final class EditorTexts {   // one function of BuildContext for each text
  howMany, conditionTitle, conditionEmpty, moveUp, moveDown, copy, delete, cancel, changeDirection, dropToDelete;
  final String Function(BuildContext, int) number;
  final String Function(BuildContext, {required String label, required int index, required int total, required int depth}) blockPosition;
}
final class EditorTheme { appearances (Map<String, BlockAppearance>), colors, styles, texts, icon(EditorIcon, Color, double) }

class ProgramView extends StatefulWidget { const ProgramView({required this.controller, required this.theme}); }
String plainLabel(BuildContext context, Node node, EditorTheme theme);          // tokens replaced by words

// app
Map<String, BlockAppearance> blockAppearances(VectorArt art);
EditorTheme appEditorTheme(VectorArt art);
```

**Decisions:**
- Three additions to the sketch in spec section 4.2. `icon` receives the block, because Turn's arrow depends on its direction. `chipText` exists because «مرتين» is a word and not a number. `bodyLabel` gives "Else" without the editor knowing about If/else.
- A `[token]` with a field's name becomes a white chip; one with an input's name becomes a condition slot. The code never names a block type.
- Icons: Move `up`; Turn `right` or `left`; Repair and "on a broken machine" `wrench`; Repeat `loop`; If and If/else `fork`; path ahead, left and right `up`, `left`, `right`. A palette Turn tile shows `right`.
- `meaning` uses the `mean…` texts, with `CodeRole.otherwise` giving `meanElse` and `emptyBody` giving `meanPass`. Repeat uses `blockRepeat` with the number filled in. If with an empty slot gives `meanIfEmpty`.
- Measurements from the approved screens, in dp: header at least 48 high, with 12 at the start and 4 at the end; Else row 36; closing edge 15; nested area starts 14 in, with 6 padding and at least 46 high; block corners 11; 4 between blocks; dark bottom edge 3. Number chip corners 8; condition slot fully round. Bench padding 16 above, 14 at the sides, and 60 below, so there is always an empty place to tap.
- Outlines: selected 3 dp ink; running 4 dp marigold; problem 4 dp coral. If several apply: problem, then running, then selected.
- Heights are minimums, and labels are a `Wrap`, so large text makes a block taller.
- The grip is drawn 48 × 48 dp but does nothing until Task 17.
- The view scrolls to `activeId`, `problemId` or a newly selected block whenever one of them changes. The problem block shakes 6 dp for 300 ms. With `MediaQuery.disableAnimations`, scrolling jumps and nothing shakes.
- A screen reader hears `blockPosition` for each statement: its place in its own list, that list's length, and its depth.

- [x] **Step 1: Write the fake theme.** Fixed English words, a coloured square for each icon, and appearances for the eight types. It is used by all `block_editor` widget tests.

- [x] **Step 2: Write the failing editor tests.** Pump `ProgramView` at 360 × 740 with level 10's solution, once in each reading direction.

| Test | Expected |
|---|---|
| Nesting edge | a nested block's start side is at least 14 dp inside its parent's start side: left in English, right in Arabic |
| Grip | at the end of the header: right in English, left in Arabic |
| Header height | at least 48 dp for every statement |
| Text at 200% | `tester.takeException()` is null, and every label and chip lies inside its block |
| Depth 3 with the longest condition label | the same |
| `showActive` on a block below the edge, in a 200 dp high view | the block is fully visible afterwards |
| `showProblem` with animations disabled | coral outline; one pump settles it |
| Empty condition slot | shows `conditionEmpty` |
| Screen reader | the first nested block of level 10 reads "…Block 1 of 2, level 2" |
| Source search in `packages/block_editor/lib` | no `'core.` and no `'robot.` |

- [x] **Step 3: Write the failing app tests**

```dart
test('every block has an appearance', () => expect(blockAppearances(art).keys.toSet(), {for (final spec in mvpLibrary.specs.all) spec.type}));
```

In both languages: `plainLabel` for Repeat is `Repeat 2 times` / `كرّر مرتين` for 2, and `Repeat 6 times` / `كرّر 6 مرات` for 6; with `NumberStyle.arabic` it is `كرّر ٦ مرات`. No label, palette label or meaning of any block contains `[`. Check each meaning against its `mean…` text.

`program_picture_test.dart`: golden pictures of the level 10 solution at 360 dp in English and Arabic, and one of the English program with a selected, a running and a problem block.

- [x] **Step 4:** Run `flutter test` in `packages/block_editor` and `app`. Expected: fails to compile.
- [x] **Step 5:** Implement the theme classes and `ProgramView`. Rebuild with `ListenableBuilder`. Give each block `ValueKey(node.id)`, so a block keeps its state when it moves within its list.
- [x] **Step 6:** Implement the eight appearances and `appEditorTheme`.
- [x] **Step 7:** Run `flutter test --update-goldens test/program_picture_test.dart` in `app`. Compare the pictures with "Selected block" and "How blocks fit together" in the approved [English](../specs/2026-12-22-robofix-screens.html) and [Arabic](../specs/2026-12-22-robofix-screens-ar.html) screens. Fix differences first. **Show the pictures to the user.**
- [x] **Step 8:** Run `tool/check.sh`. Expected: `All checks passed.`
- [x] **Step 9:** Commit `feat(block_editor): draw programs as blocks`.

### Task 16: Editing by tapping

**Files:**
- Create: `packages/block_editor/lib/src/palette/palette.dart`, `lib/src/program_view/{block_toolbar,number_picker,condition_picker}.dart`
- Create: `app/lib/screens/editor_preview/editor_preview.dart` (temporary)
- Modify: `block_view.dart`, `block_label.dart`, `program_view.dart`, `app/lib/main.dart`
- Test: `packages/block_editor/test/{tapping,tap_solutions}_test.dart`, `test/support/tap_builder.dart`, `app/test/editor_preview_test.dart`

**Interfaces:**
- Consumes: Tasks 14 and 15.
- Produces: `class BlockPalette extends StatelessWidget { const BlockPalette({required this.controller, required this.theme}); }`. `ProgramView` now reacts to taps.

**Decisions:**

| Tap on | Result |
|---|---|
| Palette tile | `addFromPalette` |
| Block | selects it; tapping the selected block again deselects it |
| Empty bench | deselects |
| Number chip | opens the number picker |
| Leading icon of a block with a `ChoiceField` | `cycleChoice`, when more than one value is allowed. This is how Turn changes direction |
| Condition slot | opens the condition picker |

- The palette shows `controller.palette`; conditions are never in it. Tiles are 46 dp high plus a label, at least 48 dp wide and at most 84 dp. Six fit across 360 dp; with more, it scrolls sideways. When it is empty (level 7), nothing is drawn.
- **Changed after the review (2026-12-23):** the toolbar is `BlockToolbar({controller, theme})` in `lib/src/toolbar/`, a fixed row between the program and the palette. The level screen (Task 22) must place it there, also in levels without a palette. When nothing is selected or the program runs, its tools are disabled, not hidden.
- The toolbar has: move up, move down, copy, bin and, for a block with several allowed choices, change direction. Buttons are 48 × 48 dp. Move buttons are disabled at the ends. Copy and bin are absent when the level forbids them. The toolbar is hidden while locked.
- The number picker is a bottom sheet titled `howMany`, with one button per allowed value and Cancel. It has no keyboard.
- The condition picker is a bottom sheet titled `conditionTitle`, with one 64 dp row per entry from `conditionsFor`, and Cancel. A filled slot also has a Delete row, because every drag action needs a tap alternative.
- Both pickers call the controller only after they close. The controller ignores the call if a run has started meanwhile, or if the block is gone.
- Chips and slots may look smaller than 48 dp, but their touch area is at least 48 × 48 dp.

- [x] **Step 1: Write the tap builder.** `Future<void> buildByTapping(WidgetTester tester, EditorController controller, Program wanted)` uses real taps only. For each statement of `wanted`, in reading order: select its parent, or tap the empty bench for the main program; tap its palette tile; tap Move down until it is in the wanted list and position, failing after 20 taps; then set its number, direction and condition. Selecting the parent first matters: with a level 2 container selected, adding another container is refused as too deep.

- [x] **Step 2: Write the failing tests**

```dart
for (final direction in TextDirection.values) {
  for (final number in [1, 2, 3, 5, 8, 9, 10]) {
    testWidgets('level $number can be built by tapping, ${direction.name}', (tester) async {
      final level = loadLevel(number);
      final controller = controllerFor(level);
      await pumpEditor(tester, controller, direction);      // palette below the program, 360 x 740
      await buildByTapping(tester, controller, level.solution!);
      expect(python(controller.program), python(level.solution!));
    });
  }
}
```

Level 4: tapping the arrow of its one wrong Turn gives the solution. Level 7: Move up alone, one position at a time from the top, gives the solution. Level 6 has no program to edit. Run both in both directions.

| Also test | Expected |
|---|---|
| Number picker | exactly 2 to 9; choosing 6 changes the chip; Cancel changes nothing |
| Level 9's condition picker | one row: path ahead |
| Level 10's condition picker | two rows: on a broken machine, path ahead |
| Delete in the condition picker | the slot is empty again |
| Lock while a picker is open, then choose | the program is unchanged |
| Delete the block while its picker is open, then choose | no crash |
| Level 7's toolbar | no copy, no bin; no palette |
| Locked | tools disabled; taps on tiles, chips and slots change nothing |
| Touch areas | every control passes `androidTapTargetGuideline` |
| Text at 200% | toolbar, palette and both pickers: no overflow, every button can be reached |
| Two quick taps on a tile | two blocks |

- [x] **Step 3:** Run `flutter test` in `packages/block_editor`. Expected: fails to compile.
- [x] **Step 4:** Implement the palette, toolbar and pickers. The bottom sheets receive the controller and theme as arguments, because they are drawn outside `ProgramView`.
- [x] **Step 5:** Run the tests again. Expected: all pass.
- [x] **Step 6: Add the temporary preview.** `EditorPreview` opens level 10 from the app's assets with the real theme, and has buttons for language, undo, redo and start over. `RoboFixApp` shows it as its home. Task 22 replaces and deletes it. Its test: build two blocks, select one, change the language. Expected: the same program, selection and undo state, now right to left.
- [x] **Step 7:** Run `tool/check.sh`. Expected: `All checks passed.`
- [x] **Step 8:** Run the app on the emulator and build level 10 by tapping, in both languages. Save one picture of each.
- [x] **Step 9:** Commit `feat(block_editor): edit programs by tapping`.
- [ ] **Step 10: [You]** Try the preview on the emulator or a phone. Changing how tapping feels is cheap now and expensive after Task 22.

### Task 17: Editing by dragging
- **Files:** `lib/src/drag/`
- **Main tests:** all level solutions are built with real drag gestures, in both directions; swiping the palette sideways never lifts a block; swiping the program scrolls it; dropping on the bin deletes; a refused drop returns the block; **a second finger cannot start another drag; an interrupted drag changes nothing.**
- Follows `docs/decisions/0001-drag-interaction.md`. Adds `isDragging` to the controller.
- **From the drag test:** when a drag starts on top of a drop area, Flutter calls the area's `onMove` before the block's `onDragStarted`. Read the block from the drag details, and test moving blocks that are already placed.

### Task 18: Python panel

**Approved and built on 2026-12-23.** It does not depend on Task 17 or on the drag test.

**What the player gets:** a button opens a panel with the program as real Python. Tapping a line selects its block, and selecting a block marks its lines. In Arabic, each line has its meaning below it.

**Files:**
- Create: `packages/block_editor/lib/src/code_panel/{code_panel,code_tokens}.dart`
- Modify: `block_editor/lib/src/theme/editor_theme.dart`, `lib/src/program_view/program_view.dart`, `lib/block_editor.dart`
- Modify: `app/lib/theme/{app_colors,app_editor_theme}.dart`, `app/lib/screens/editor_preview/editor_preview.dart`
- Test: `packages/block_editor/test/{code_tokens,code_panel}_test.dart`, `app/test/{program_picture,editor_preview}_test.dart`

**Interfaces:**
- Consumes: `codeView(program, emitters)`, `CodeLine`, `CodeRole` and `CodeEmitter` from `program_model`; `BlockAppearance.meaning`; `EditorController.select`.
- Produces:

```dart
class CodePanel extends StatefulWidget {
  const CodePanel({
    required EditorController controller,
    required EditorTheme theme,
    required Map<String, CodeEmitter> emitters,    // the app passes mvpLibrary.emitters
    required bool showsMeanings,                   // the app passes true in Arabic
    required VoidCallback onClose,
  });
}

enum CodeTokenKind { keyword, call, plain }
typedef CodeToken = ({String text, CodeTokenKind kind});
List<CodeToken> codeTokens(String line);           // joined, the texts give the line back

// New in the theme
// EditorColors: codeBackground, codeText, codeKeyword, codeCall, codeSelected, codeMeaning
// EditorStyles: code, meaning
// EditorTexts:  codeTitle (pythonTitle), closeCode (backToBlocks), codeEmpty (issueEmptyProgram)
```

**Decisions:**

| Question | Decision |
|---|---|
| Where the panel is | A normal widget, not a modal sheet. The screen shows it **in place of the toolbar and palette**, below the program. So nothing covers the program, and a block found by tapping a line is really visible |
| Size | As high as its lines need, at most 60% of the room shared with the program. Then its lines scroll. The title and "Back to blocks" always stay visible |
| Which lines are marked | All lines the selected block writes itself: its first line, `else:` and `pass`. Not the lines of blocks inside it |
| Tap on a line | Same rule as a tap on a block: selects it, and a second tap deselects it. Does nothing while locked |
| Following the selection | A newly selected block's first line scrolls into view in the panel. `ProgramView` also brings the selected block back into view when its own height shrinks, for example when the panel opens |
| Direction | Code always starts on the left, also in Arabic. The meaning starts on the reading side |
| Digits | Code always uses 0–9. Meanings use the player's digits |
| Large text | Code never wraps, because broken lines are not Python. All lines share one size: the system's text size, reduced until the longest line fits. Meanings wrap normally |
| Colours of code | Keywords (`for in if else pass while def return not and or`), names before `(`, and the rest. This works on text, so `block_editor` still knows no block names |
| Empty program | No code. The panel shows `codeEmpty` |
| Screen reader | Each line is one button: the code, then its meaning when meanings are shown, and whether it is selected |

**Values from the approved screens:** background `ink`; text `#E7EDFF`; keyword `#FFC95C`; call `#74E3C6`; selected line `#33447F` with a 4 dp marigold bar at the start side; meaning `#B9C7F0`, white on the selected line. Contrast was measured on 2026-12-23: at least 5.5 to 1 in every combination. Code is Adwaita Mono 15, meaning 14. The panel is white with 28 dp top corners, the code box has 16 dp corners. "Back to blocks" is the marigold main button, 52 dp high.

**One difference from the pictures:** a line is at least 48 dp high, not 28 dp, because children tap it and the project rule is 48 dp. A long program scrolls sooner.

**Also in this task:** picker titles and the panel title take the display typeface of `titleLarge`. This closes a small point from the editor review.

- [x] **Step 1: Write the failing token test**

```dart
test('colours', () {
  expect(codeTokens('for step in range(6):'), [
    (text: 'for', kind: CodeTokenKind.keyword), (text: ' step ', kind: CodeTokenKind.plain),
    (text: 'in', kind: CodeTokenKind.keyword), (text: ' ', kind: CodeTokenKind.plain),
    (text: 'range', kind: CodeTokenKind.call), (text: '(6):', kind: CodeTokenKind.plain),
  ]);
  expect(codeTokens('robot.turn_left()').map((t) => t.text), ['robot.', 'turn_left', '()']);
});
test('no text is lost', () {
  for (final n in [1, 2, 3, 4, 5, 7, 8, 9, 10]) {
    for (final line in codeView(loadLevel(n).solution!, mvpLibrary.emitters)) {
      expect(codeTokens(line.text).map((t) => t.text).join(), line.text);
    }
  }
});
```

Also: `if ___:` keeps `___` plain, and `information()` is one call, not the keyword `in`.

- [x] **Step 2: Write the failing panel tests.** Pump `ProgramView` above `CodePanel` at 360 × 740 with level 10's solution. Lines have the key `ValueKey('code line $index')`. Run the first four rows in both reading directions.

| Test | Expected |
|---|---|
| The lines | the same text, in the same order, as `codeText(codeView(...))` |
| Tap each line | `selectedId` is that line's `nodeId`, and its block is fully visible in `ProgramView`. A second tap deselects |
| Select the If/else | its `if` and `else:` lines are marked; the lines inside are not |
| Position | the code's left edge is the same in both directions and grows by four characters per level; in Arabic the meaning ends at the right |
| Meanings on, then off | one meaning per line, then none |
| Select a block whose line is outside the panel | the line scrolls into view |
| Select a block near the end, then open the panel | the block is still visible in the smaller program view |
| Empty Repeat | a `pass` line; tapping it selects the Repeat |
| Empty program | `codeEmpty`, no lines |
| Add, change and undo a block while the panel is open | the lines follow at once |
| Locked | tapping a line changes nothing |
| 200% text, 320 dp wide | no overflow, no code line wraps, all lines have the same size, "Back to blocks" is visible |
| Touch and labels | `androidTapTargetGuideline` and `labeledTapTargetGuideline` pass |
| Screen reader | a tap action on a line selects its block; the selected line says so |
| "Back to blocks" | calls `onClose` once |

- [x] **Step 3: Write the failing app tests**

| Test | Expected |
|---|---|
| Pictures | level 10 with one line selected, in English and in Arabic, and Arabic at 200% text |
| Arabic digits | the meaning says `كرّر ٨ مرات`, the code still says `range(8)` |
| Preview: open Python, tap a line, close | the toolbar and palette return and the block is still selected |
| Preview: change the language while the panel is open | it stays open with the same selection; meanings appear in Arabic and disappear in English |
| Picker title | uses Red Hat Display 800 in English, with Droid Arabic Kufi for Arabic letters |

- [x] **Step 4:** Run `flutter test` in `packages/block_editor` and `app`. Expected: fails to compile.
- [x] **Step 5:** Implement `codeTokens`, then the theme additions, then `CodePanel`. It listens to the controller. Measure the longest line with a `TextPainter` to find the shared text size.
- [x] **Step 6:** Make `ProgramView` scroll to the selected block when its height shrinks.
- [x] **Step 7:** Add the colours, styles and texts to the app theme. Add a `showPython` button with the `code` icon to the preview, which swaps the toolbar and palette for the panel.
- [x] **Step 8:** Run both test folders again. Expected: all pass, except the new pictures.
- [x] **Step 9:** Run `flutter test --update-goldens test/program_picture_test.dart` in `app`. Compare the pictures with "Python view" in the approved [English](../specs/2026-12-22-robofix-screens.html) and [Arabic](../specs/2026-12-22-robofix-screens-ar.html) screens. Only the line height and the place of the panel may differ. No older picture may change, except the picker titles.
- [x] **Step 10:** Run `tool/check.sh`. Expected: `All checks passed.`
- [x] **Step 11:** On the emulator, open the panel, tap every line of level 10 and check that its block is marked. Do it in both languages and save one picture of each.
- [x] **Step 12:** Commit `feat(block_editor): show the program as Python`.
- [ ] **Step 13: [You]** Try the panel in the preview.

**Left for Task 22:** the screen must limit the panel to 60% of the room it shares with the program, and Back closes the panel before it leaves the level.

# M3. Playable level

**Finish line:** levels 1–5 can be played from start to finish in Arabic and English.

**Approved on 2026-12-23, without Flame.** M3 does not need the drag test: everything can be done by tapping. Task 17 adds dragging to the same screen later.

**One change to the design: the workshop is drawn without Flame.** The specification named Flame, a game engine. The workshop has one robot that moves one tile at a time, and Flutter's own drawing and animation can do that.

| Checked in a throwaway copy on 2026-12-23 | Flame | Flutter's own drawing |
|---|---|---|
| When nothing moves | keeps drawing: still asked for a new frame after 200 frames | stops |
| Effect on the phone | uses battery while the child thinks | none |
| Effect on tests | "wait until everything is still" never ends, so every full-screen test needs a workaround | works |
| A stopped animation | – | ends cleanly, and its future completes once |

Without Flame the app also has one outside package less.

**Who owns what in M3**

| Part | Owns |
|---|---|
| `game_scene` | Drawing a room and moving Bolt. Knows no program, no level and no text |
| `RunController` (app) | Running, pausing, stopping, and what is highlighted. Knows no widgets |
| `LevelScreen` (app) | Layout, messages and buttons |

**Situations to cover in M3, most likely first**

1. Run is tapped twice, or Reset is tapped in the middle of a move. One run; nothing keeps moving. (Task 21)
2. A tap is refused because the level is full or the block is too deep. A message says so. (Task 22)
3. The phone rings during a run. The run stops, and the program is there afterwards. (Tasks 21 and 22)
4. A tall map, large text and a message at once on a small phone. The program can still be seen and every button works. (Task 22)
5. The child leaves the level during a run. No crash and no work goes on. (Tasks 21 and 22)

### Task 19: Workshop drawing

**Files:**
- Create: `packages/game_scene/lib/src/workshop/{workshop_scene,workshop_controller,workshop_view,workshop_painter}.dart`
- Modify: `packages/game_scene/lib/game_scene.dart`, `packages/game_scene/pubspec.yaml` and `app/pubspec.yaml` (remove `flame`; `game_scene` no longer needs `execution_engine` either), spec sections 3.1, 3.2, 8 and 12
- Test: `packages/game_scene/test/workshop_view_test.dart`, with pictures in `test/goldens/`

**Interfaces:**
- Consumes: `VectorArt`; `RobotWorld`, `RoomMap`, `Tile` and `Facing` from `robot_world`.
- Produces:

```dart
/// What the player sees. A copy, because a RobotWorld changes while it runs.
@immutable
final class WorkshopScene {
  WorkshopScene.of(RobotWorld world, {Tile? problem});
  final RoomMap map;
  final Tile bolt;
  final Facing facing;
  final Set<Tile> broken, fixed;
  final Tile? problem;                              // marked in coral
}

class WorkshopController extends ChangeNotifier {
  WorkshopScene? get scene;
  void show(WorkshopScene scene);                   // at once
}

class WorkshopView extends StatefulWidget {
  const WorkshopView({
    required WorkshopController controller,
    required VectorArt art,
    required String Function(BuildContext, WorkshopScene) describe,   // for screen readers
    double maxTile = 48,
  });
}
```

**Decisions:**
- A tile is `min(48, width / columns, height / rows)` dp, so a map never overflows. The room is centred.
- Values from the approved screens, for a 48 dp tile: a 45 dp square with 9 dp corners. Floor `#DCE6FB` with a 3 dp edge `#B3C5EF`. Wall `#3A62DA` with a 7 dp edge `#17307F` and a short line `#2A4DBA`. Problem tile `#FFD2CA` with a 4 dp coral border. Bolt is drawn at 0.9 of its size.
- `bolt_top` looks right, which is `east`. Turn it by quarter turns. Order from back to front: tiles, dock, machines, Bolt.
- The map never mirrors: `(0, 0)` is at the top left in every language.
- The whole room is one item for a screen reader, with the text from `describe`.

- [x] **Step 1: Write the failing tests**

| Test | Expected |
|---|---|
| Level 3's map in both reading directions | the same pixels |
| Bolt facing each of the four directions | one picture with all four; compare with the approved art |
| Level 4 with one broken and one fixed machine, a dock, walls and a problem tile | one picture |
| Rooms of 7 × 1, 5 × 4 and 4 × 4 in 320 × 120, 328 × 250 and 700 × 300 | inside the given size, whole tiles, never above 48 dp |
| The world changes after `WorkshopScene.of(world)` | the scene does not |
| `describe` | its text is the room's label |
| No scene yet | an empty box, no error |

- [x] **Step 2:** Run `flutter test` in `packages/game_scene`. Expected: fails to compile.
- [x] **Step 3:** Implement with one `CustomPainter`. It repaints only when the scene or size changes.
- [x] **Step 4:** Run `flutter test --update-goldens` and compare with "Running" and "Pieces on the map" in the approved [screens](../specs/2026-12-22-robofix-screens.html).
- [x] **Step 5:** Remove `flame` from both `pubspec.yaml` files and update the specification.
- [x] **Step 6:** Run `tool/check.sh`. Expected: `All checks passed.`
- [x] **Step 7:** Commit `feat(game_scene): draw the workshop`.

### Task 20: Workshop animation

**Files:**
- Modify: `workshop_controller.dart`, `workshop_view.dart`, `workshop_painter.dart`
- Test: `packages/game_scene/test/workshop_animation_test.dart`

**Interfaces:**
- Produces, on `WorkshopController`:

```dart
bool lessMovement;                                          // the screen sets it
Future<void> moveTo(WorkshopScene after, Duration time);    // from what is shown now
Future<void> bump(Duration time);                           // Bolt hits something ahead
Future<void> wait(Duration time);                           // only highlighting
```

**Decisions:**
- `moveTo` compares the two scenes, so it needs no list of commands: another tile slides Bolt, another direction turns it the short way, a newly fixed machine changes from broken to fixed.
- A bump moves Bolt a quarter tile ahead and back.
- With `lessMovement`, `moveTo` fades between the two scenes. A bump does not move Bolt; the problem tile shows it.
- Every future completes exactly once and never with an error: when the time is over, when `show` replaces the scene, when another animation starts, and when the view goes away. The last scene asked for is then shown.
- Without a view on the screen, every future completes at once. So `RunController` can be tested without drawing.

- [x] **Step 1: Write the failing tests**

| Test | Expected |
|---|---|
| `moveTo` one tile east, 400 ms | halfway after 200 ms, there after 400 ms, future completed once |
| From north to west | turns a quarter to the left, not three quarters to the right |
| Repair | the machine is fixed at the end; Bolt has not moved |
| `bump` | a quarter tile ahead at 50%, back at the end |
| `show` in the middle of a move | the future completes, the new scene is shown exactly, no frame is waiting |
| A second `moveTo` in the middle of the first | both futures complete once; the end is the second scene |
| The view is removed in the middle of a move | the future completes; no exception |
| No view | all three futures complete |
| `lessMovement` | Bolt is never drawn between two tiles |
| At rest | `tester.binding.hasScheduledFrame` is false |

- [x] **Step 2:** Run the test. Expected: fails to compile.
- [x] **Step 3:** Implement with one `AnimationController` in the view's state.
- [x] **Step 4:** Run `tool/check.sh`. Expected: `All checks passed.`
- [x] **Step 5:** Commit `feat(game_scene): animate the workshop`.

### Task 21: Run controller

**Files:**
- Create: `app/lib/screens/level/{run_controller,bolt_speed}.dart`
- Test: `app/test/run_controller_test.dart`

**Interfaces:**
- Consumes: `EditorController`, `WorkshopController`, `LevelRunner`, `validateProgram`.
- Produces:

```dart
enum RunState { editing, running, paused, solved, failed }

enum BoltSpeed { slow(700), normal(400), fast(180); final int milliseconds; }

class RunController extends ChangeNotifier {
  RunController({required Level level, required EditorController editor,
      required WorkshopController workshop, BoltSpeed speed = BoltSpeed.normal});
  BoltSpeed speed;                   // used from the next step on
  RunState get state;
  int get room;                      // the room that is shown, from 0
  int? get passedRoom;               // set while the next room is about to open
  ProgramIssue? get issue;           // why Run did not start; the next edit clears it
  LevelFailure? get failure;
  void run();
  void step();
  void reset();
  void previewRoom(int room);
  void interrupt();                  // Android hides the app
}
```

**What each button does**

| State | Run | Step | Reset |
|---|---|---|---|
| editing | checks the program, then runs | checks the program, does one step, then `paused` | – |
| running | nothing | pauses after the current move | back to editing, room 1 |
| paused | goes on running | one step; ignored while Bolt still moves | back to editing, room 1 |
| solved, failed | nothing | nothing | back to editing, room 1 |

**Decisions:**
- Starting a run: `editor.lock()` first, then `showActive`. `lock()` clears the last problem.
- One step calls `LevelRunner.step()` once and handles its events in order: `showActive` for a started block or a checked condition, then the animation. A step with a command takes the full time, a step that only highlights takes half.
- The run stops with a bump: `workshop.bump`, then the problem tile and `showProblem`. "Nothing to repair" marks Bolt's tile without a bump. The state changes to `failed` only after that.
- A room that is finished shows its message for 1.5 seconds at every speed before the next room opens. One step would be too short to read it.
- After Reset, a block with a problem stays marked until the next edit or run, so the player still knows where to look.
- `interrupt()` resets a running or paused level. It leaves editing, solved and failed as they are.
- Each run has its own number. After every `await`, a run whose number is old stops without touching anything. This covers Reset, a second Run and `dispose`.
- If `validateProgram` finds several issues, the first in reading order is shown. An empty program has no block to mark.

- [x] **Step 1: Write the failing tests.** Most run without a view, so they are instant. Those about timing pump a `WorkshopView`.

| Test | Expected |
|---|---|
| The solution of each of levels 1–5 and 7–10 | `solved`, in the last room, the editor still locked |
| Each starter that is not empty | `failed`, with the same message as `LevelRunner` alone |
| Empty program; an If without a condition | `editing`, the matching issue, the If marked; the next edit clears it |
| Two calls of `run()` | the workshop gets each move once |
| Step in editing, then Step again | one block each, `paused` |
| Step during a run, then Run | pauses after the current move, then finishes the level |
| Reset in the middle of a move | `editing`, Bolt at the start, no active block, nothing moves later |
| Bump in level 1 | the wall's block is marked, the problem tile is Bolt's tile |
| Level 8 with a program that works only in room 1 | `failed`, room 1 (the second), `otherRoom` |
| Step after a finished room | opens the next room only |
| `previewRoom(1)` in editing, then Run | shows room 2; the run starts in room 1. Ignored while running |
| `interrupt()` in each state | as decided above |
| `dispose` in the middle of a move | no exception, no later call |
| Speeds | a move takes 700, 400 and 180 ms; a highlight half of that |
| A block whose code throws | `failed` with `internalError`; the program is unchanged |

- [x] **Step 2:** Run the test. Expected: fails to compile.
- [x] **Step 3:** Implement.
- [x] **Step 4:** Run `tool/check.sh`. Expected: `All checks passed.`
- [x] **Step 5:** Commit `feat(app): run programs in the workshop`.

### Task 22: Level screen

**Files:**
- Create: `app/lib/screens/level/{level_screen,level_header,room_tabs,run_bar,message_card,level_messages}.dart`
- Create: `app/lib/wiring/game_content.dart`, `app/lib/theme/main_button.dart`
- Create: `app/lib/screens/level_picker/level_picker.dart` (temporary, until Task 28)
- Delete: `app/lib/screens/editor_preview/`, its test moves to the level screen
- Modify: `app/lib/main.dart`, `app/lib/l10n/*.arb`
- Test: `app/test/{level_screen,level_messages,level_pictures,play_levels}_test.dart`, `app/test/support/play.dart`, `app/integration_test/play_levels_test.dart`

**Interfaces:**
- Consumes: Tasks 13–16 and 18–21.
- Produces:

```dart
/// Art, editor theme and levels, loaded once.
final class GameContent {
  static Future<GameContent> load(AssetBundle bundle);
  Future<Level> level(int number);                       // throws FormatException when damaged
  Future<LevelText> text(int number, Locale locale);
}

class LevelScreen extends StatefulWidget {
  const LevelScreen({required GameContent content, required Level level, required int number,
      required VoidCallback onBack, VoidCallback? onNext});
}

LevelMessage? levelMessage(AppText text, NumberStyle style, {required RunController run,
    required EditorController editor});               // text, isGood
```

**Layout on a phone, from top to bottom**

| Part | Rule |
|---|---|
| Header, on cobalt | Back, `levelNumber`, Start over, Show Python. As in the approved picture, only the number is shown: a title does not fit beside the buttons. A screen reader gets the title too, with `levelWithTitle`. The hint button comes in Task 27 |
| Room tabs | only in levels with several rooms. Tapping one previews it while editing. A check marks a passed room |
| Workshop | together with header and tabs at most 40% of the height |
| Program | takes the room that is left |
| Message | between the program and the tools, coral or mint border, with an icon. The program becomes shorter and keeps the marked block in view |
| Tools and palette | disabled while running. In `failed` and `solved` the message takes their place, as in the approved picture |
| Run bar | Undo, Redo, Step, and the main button |

- **Main button:** Run while editing or paused, Reset otherwise. While paused, a Reset button takes the place of Undo and Redo, because both are locked then. Undo and Redo are dimmed while running. Step is disabled in `failed` and `solved`.
- **Double tap:** for 400 ms after a tap, the main button ignores another one, because it has changed its meaning. Without this, a double tap on Run would start and stop the run.
- **Python panel:** takes the place of the workshop, tools, palette and run bar while the program stays, because a tall map leaves room for only two or three lines of code. The approved picture still shows the map; this is a change. It can be opened only while editing. The screen limits it to 60% of the room it shares with the program.
- **Wider than high** (a turned phone, split screen): two columns. Header, tabs, workshop and run bar at the start side; program, message, tools and palette at the end side. In one column, a turned phone would have no room for the program. Task 34 refines this for tablets.
- **Back** closes, in this order: an open picker, the Python panel, the level.
- **Messages:** exactly the table in spec section 5.4, from the existing texts `fail…`, `issue…`, `roomWorks`, `limitBlocks` and `limitDepth`. The other refusals cannot come from a tap and show nothing. A screen reader says each new message by itself (`liveRegion`), and a refused tap says it again.
- **Solved, for now:** a mint message `fixed` with `nextLevel`. Task 25 replaces it.
- **Level picker, for now:** a list of the levels that work: 1–5 and 7–10, with their titles, and a language button. Level 6 needs Task 26. A damaged level shows `levelBroken` and stays on the list.
- **New texts for screen readers**, because the map needs more than Bolt's place. They wait for the Arabic review (Task 31) like all others:

| Key | English | Arabic |
|---|---|---|
| `a11yBroken` | Broken machine in column [n], row [row] | آلة معطّلة في العمود [n]، الصف [row] |
| `a11yFixed` | Working machine in column [n], row [row] | آلة تعمل في العمود [n]، الصف [row] |
| `a11yDock` | Charging dock in column [n], row [row] | محطة الشحن في العمود [n]، الصف [row] |

- [x] **Step 1: Write the failing message tests.** Every row of spec section 5.4, both limits and all three issues, in both languages and with both digit styles. No text contains `[`. Two broken machines use the plural.

- [x] **Step 2: Write the failing screen tests**

| Test | Expected |
|---|---|
| Every level at 360 × 640 and 360 × 740 | workshop part at most 40%; the program at least 120 dp high; no overflow |
| 740 × 360 | two columns, workshop on the left in English and on the right in Arabic; the map itself does not mirror; no overflow |
| 320 × 640 and 200% text, with a message | no overflow; Run, Step, Reset and the message can be reached |
| Adding a fourth block in level 5 | `limitBlocks` with 3; a selection clears it |
| Run with an empty If below the edge | the block is in view and marked, the message shows |
| Running a long program | the active block is always fully in view |
| Failed, then Reset | the message goes, tools and palette return, the program is the same |
| Back with a picker, the Python panel, nothing open | closes only that; then leaves the level |
| Leaving during a run | no exception, nothing moves on |
| Android hides the app during a run (`AppLifecycleState.paused`) | editing state, same program |
| The window changes from 360 × 740 to 740 × 360 and back, while editing and while running | same program, selection, state and room |
| The language changes while editing | same program, selection and undo; new texts |
| Two quick taps on `nextLevel` | `onNext` is called once |
| A double tap on Run | one run |
| Touch areas and labels, in every state | both guidelines pass |
| The map's label in level 4 | Bolt, one broken machine and the dock, in the right columns and rows |
| A damaged level file | `levelBroken`, no crash |

- [x] **Step 3: Write the failing full-app test.** `play.dart` opens a level from the picker, builds its solution by tapping, taps Run and waits for `fixed`. Play levels 1–5 in both languages as widget tests. `integration_test/play_levels_test.dart` plays levels 1 and 5 in both languages on the emulator with the same helper. The helper is the app's own: it finds blocks by their keys and buttons by the texts of the current language. The tap builder of `block_editor` stays there, because it uses fake English texts.
- [x] **Step 4:** Run `flutter test` in `app`. Expected: fails to compile.
- [x] **Step 5:** Implement `levelMessage`, then the parts, then `LevelScreen`, then the picker. Move the preview's language and panel tests to the level screen and delete the preview.
- [x] **Step 6:** Run the tests again. Expected: all pass, except the new pictures.
- [x] **Step 7:** Make pictures of level 4 editing, level 8 running, level 8 failed in room 2 and level 1 solved, each in English and Arabic. Compare them with "Running" and "Something went wrong" in the approved [English](../specs/2026-12-22-robofix-screens.html) and [Arabic](../specs/2026-12-22-robofix-screens-ar.html) screens.
- [x] **Step 8:** Run `tool/check.sh`. Expected: `All checks passed.`
- [x] **Step 9:** On the emulator, run the integration test, then play level 4 with real taps in Arabic. Save a picture of a run and of a failure.
- [x] **Step 10:** Commit `feat(app): play levels`.
- [x] **Step 11:** One independent review of Tasks 18 to 22, as after Task 16. Fix what matters with tests that fail first.
- [ ] **Step 12: [You]** Play levels 1–5 in both languages. Look at the speed of Bolt, the size of the map and the place of the messages.

**Changed after the review (2026-12-23):**
- After Run or Reset, Undo and Redo also ignore taps for 400 ms.
- The next level opens only if the player is still on the level that asked for it.
- A screen reader hears which block has a problem, which block runs when stepping, and which rooms are done. New texts: `a11yProblem`, `a11yRunning`, `a11yRoomDone`.
- An upright window with less than 568 dp of free height scrolls above the run bar. Large text needs more.
- Python takes 75% of its column in the two-column layout, and its title and button stay on one line.
- When stepping, the message about a finished room does not make the player wait.

# M4. Complete game

**Finish line:** a new player can go from Start to level 10 offline in either language, and an Arabic speaker has checked the wording.

**Approved on 2026-12-23.** M4 does not need the drag test: everything can be done by tapping. Sound comes in Task 32, tablets in Task 34.

**Checked on 2026-12-23, before writing these steps**

| Question | Answer | How |
|---|---|---|
| Can level 6 use the `RunController` of Task 21? | Yes. All three rounds end on the tile the level file names | test in a throwaway copy |
| Is the level 7 hint one Undo? | Yes, and using it twice changes nothing more | test in a throwaway copy |
| Can a hint show part of a program with the editor's own blocks? | Yes, also a Repeat without a number (`?`) | test in a throwaway copy |
| Does a link need a permission? | `url_launcher` 6.3.3 and `shared_preferences` 2.5.6 ask for none in their Android files | read in their code |
| What happens when no app can open a link? | `launchUrl` throws a `PlatformException`; it does not return false | read in its code |

**Decisions for all of M4**

| Topic | Decision | Why |
|---|---|---|
| Sound and music switches | Not shown until Task 32 adds sound | A switch that does nothing looks broken |
| A solved level's program | Not kept. Opening the level again starts it fresh | Section 4.5 saves only unfinished programs, and Replay needs a fresh start |
| Level story | Shown when a level opens without unfinished work. Not after Replay | A returning player wants to go on, not read again |
| World complete | Shown when all ten levels are fixed, not when some were skipped | "Station restored" would not be true |
| Skip on level 10 | Not offered | There is no next level to open |
| Hint button during a run | It works and pauses the run. In level 6 it is off for the few seconds Bolt moves | Section 7 says the button is always available. In level 6 the answer is already given by then |

**Situations to cover in M4, most likely first**

1. The app is killed while a program runs, or right after an edit. The work is there afterwards. (Task 24)
2. Quick taps on Next, on a level in the map, or on a tile in level 6. Only one thing happens. (Tasks 25, 26 and 28)
3. The language changes while a hint, story or question is open. It changes too, and nothing is lost. (Tasks 25, 27 and 29)
4. Saved data is damaged, or from a newer version after going back to an old app. The game starts and says so. (Task 23)
5. Large text or a turned phone on every new screen. Nothing is cut and every button works. (Tasks 25 to 30)

**New files, in `app/lib/`**

| Folder | Owns |
|---|---|
| `progress/` | What is saved, how, and which levels are open. Knows no widgets |
| `navigation/` | Which screen comes next |
| `screens/{start,station_map,predict,complete,settings,parents}/` | One screen each |
| `screens/level/` | Also the story and the hint panel |

### Task 23: Saved progress

**Files:**
- Create: `app/lib/progress/{progress,progress_json,progress_repository,progress_store}.dart`, `app/lib/wiring/phone_storage.dart`
- Test: `app/test/progress/{progress_json,progress_repository,progress_store}_test.dart`, `app/test/progress/samples/v1.json`

**Interfaces:**

```dart
@immutable final class LevelProgress {
  final bool isDone, isTidy, isSkipped;
  final int hintsShown;                      // 0 to 3
  final Map<String, Object?>? draft;         // unfinished program, not read yet
}

@immutable final class Settings {
  final BoltSpeed speed;                     // normal
  final bool lessMovement;                   // false
  final String? language;                    // null follows the phone
  final NumberStyle numberStyle;             // western
}

@immutable final class Progress { final Map<String, LevelProgress> levels; final Settings settings; }

abstract interface class ProgressRepository {
  Future<LoadResult> load();                 // never throws
  Future<void> save(Progress progress);
  Future<void> forgetDamaged();              // removes the copy of damaged data
}
final class LoadResult { final Progress progress; final bool wasReset; }

/// Two texts on the phone. The only place that uses shared_preferences.
abstract interface class TextStorage {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

class ProgressStore extends ChangeNotifier {
  ProgressStore({required ProgressRepository repository, required Progress progress,
      required List<String> levelIds});      // in order
  Progress get progress;
  LevelProgress level(String id);
  bool isUnlocked(String id);
  bool get isNewPlayer;                      // nothing done and nothing skipped
  bool get isWorldDone;
  void solve(String id, {required bool isTidy});
  void skip(String id);
  void setHints(String id, int shown);
  void setDraft(String id, Program? program);
  void changeSettings(Settings settings);
  void erase();                              // keeps the settings
  Future<void> flush();                      // saves now and waits
}
```

**Decisions:**
- One text under the key `robofix.save`: `{"version": 1, "settings": {…}, "levels": {"w1_l01": {"done": true, …}}}`. A missing value means its default, so a later version can add values without a new number.
- `load` cannot read the text, or finds a newer version: it copies the text to `robofix.save.damaged`, returns empty progress and sets `wasReset`. Nothing saved at all is a new player, not a reset.
- If reading fails, `load` tries once more. If that fails too, the game starts with empty progress and `wasReset`. The saved text may still be good, so nothing is written over it before a copy is under `robofix.save.damaged`. While no copy can be made, nothing is saved.
- One damaged level entry or setting falls back to its default. The rest stays.
- A level is open if it is the first, or if the one before it is done or skipped. This is worked out, not saved, so it cannot disagree with the rest.
- Done, tidy and the number of hints never go back, except by erasing.
- `levelIds` comes from `GameContent.levels`, so level 7 follows level 5 until Task 26 adds level 6.
- `solve` also removes the level's draft; `skip` keeps it, so the player can come back to it (changed after the M4 review, as the spec keeps the latest unfinished program). `erase` also removes the copy of damaged data.
- `ProgressStore` saves 500 ms after the last change. `solve`, `skip`, `erase` and `flush` save at once. Two saves never overlap, and the newest one wins. A failed save is tried again with the next change.
- `PhoneStorage` uses `SharedPreferencesAsync`, which finishes a write before its future completes.

- [x] **Step 1: Write the failing tests**

| Test | Expected |
|---|---|
| Everything filled in, written and read again | equal |
| `samples/v1.json` | loads; this file is never changed, and each later version adds one |
| Broken JSON, a list, `version: 99` | empty progress, `wasReset`, the text is under `robofix.save.damaged` |
| Nothing saved | empty progress, not a reset |
| One level is `5`; `hints` is `-1` or `99`; an unknown language | only that value is the default |
| Reading throws once; always | loads normally; empty progress with `wasReset`, no exception |
| Reading throws at the start and works later, then a level is solved | the old text is under `robofix.save.damaged` before the new one is written |
| Solved with a draft; skipped with a draft | the draft is gone; the draft stays |
| Fresh, after 1 is done, after 2 is skipped | open: 1; 1–2; 1–3. Level 2 is not done |
| Solved tidy, then solved untidy | still tidy |
| Ten changes in 100 ms | one save, with the last value |
| A change during a slow save | a second save after it, with the newest value |
| A save fails | no exception; the next change saves everything |
| `erase` | no levels, same settings, no drafts, no copy of damaged data |
| The saved text | contains only the keys listed above |

- [x] **Step 2:** Run `flutter test test/progress` in `app`. Expected: fails to compile.
- [x] **Step 3:** Implement.
- [x] **Step 4:** Run `tool/check.sh`. Expected: `All checks passed.`
- [x] **Step 5:** Commit `feat(app): save progress on the phone`.

### Task 24: Saving work in progress

**Files:**
- Create: `app/lib/progress/draft_reader.dart`
- Modify: `app/lib/main.dart`, `app/lib/screens/level/level_screen.dart`, `app/lib/screens/level_picker/level_picker.dart`
- Test: `app/test/progress/draft_reader_test.dart`, `app/test/draft_test.dart`, `app/integration_test/progress_test.dart`

**Interfaces:**

```dart
/// The unfinished program, or null if there is none or it cannot be used.
Program? readDraft(Level level, Map<String, Object?>? draft);
```

`LevelScreen` gets `ValueChanged<Program> onProgram`, called after each edit, undo and redo.

**Decisions:**
- A draft is dropped if it cannot be read, has an `unknownBlock`, `badField`, `wrongKind` or `notAllowed` issue, has more blocks than the level allows, or, in a reorder level, does not have exactly the starter's blocks. An empty program or an If without a condition is normal unfinished work.
- A program that equals the starter is saved as no draft.
- The app saves at once when Android hides it and when the player leaves the level. A run does not change the program, so nothing more is needed for a kill during a run.
- The draft is given to `EditorController` as `program`, and the level's own program stays its `starter`. So Start over works as before.
- Undo steps are not saved.

- [x] **Step 1: Write the failing tests**

| Test | Expected |
|---|---|
| Each reason above | null; all others return the same program |
| An edit, then 600 ms | saved |
| An edit, then the app is hidden at once | saved |
| An edit, then Back at once, then the level again | the edit is there |
| A run is on, the whole app is built again from the same storage | editing state, same program |
| The language changes | same draft |
| Opened from a draft, then Start over | the level's starter, and no draft is saved |
| Opened from a draft, a block added, saved and opened again | everything is there, and no two blocks have the same id |
| A damaged draft in level 3 | level 3 opens with its starter; level 2's draft is kept |

- [x] **Step 2:** Run the tests. Expected: fail to compile.
- [x] **Step 3:** Implement, and connect `ProgressStore` and the settings' speed and movement to the level screen.
- [x] **Step 4:** Run `tool/check.sh`. Expected: `All checks passed.`
- [x] **Step 5:** On the emulator: write and read with the real storage in `progress_test.dart`. Then build part of level 5 by hand, tap Run, kill the app with `adb shell am force-stop`, and open it again. Expected: the program is there, and nothing runs. Repeat with the kill about one second after an edit.
- [x] **Step 6:** Commit `feat(app): keep unfinished programs`.

### Task 25: Story, completion and world complete

**Files:**
- Create: `app/lib/screens/level/story_sheet.dart`, `app/lib/screens/complete/{level_complete,world_complete}.dart`, `app/lib/screens/shared/blue_page.dart`, `app/lib/navigation/level_flow.dart`
- Modify: `level_screen.dart`, `level_messages.dart`, `level_picker.dart`
- Test: `app/test/{level_flow,complete_pictures}_test.dart`

**Interfaces:**

```dart
/// Loads levels and decides what comes after each. The only code that opens
/// levels, so quick taps and a late load are handled in one place.
final class LevelFlow {
  LevelFlow({required GameContent content, required ProgressStore progress});
  Future<bool> open(BuildContext context, int number, {bool isReplay = false});  // false: damaged
}
```

`LevelScreen`: `onNext` becomes `ValueChanged<Program> onSolved`, called once, as soon as the level is solved. `LevelFlow` saves, waits, and opens the page if the level is still on screen.

**Decisions:**
- **Story:** a sheet with Bolt, the level's title, its story and Start. Start, Back and a tap outside all close it. The level behind it is ready.
- **Solved:** Bolt stands on the dock with the mint message for 0.8 seconds. Then the full blue page opens: Bolt, "Fixed!", what was learned, the tidy badge, Next, Replay and Station map. The solution is saved before the wait, so nothing is lost if the app closes.
- **Tidy badge:** shown when the program has at most `tidyBlocks` blocks. If not, nothing is said: it is a bonus, not a mistake.
- **Next** opens the next level. When all ten are fixed, it opens World complete after level 10, and after the solve that fixed the last missing one. If level 10 is solved but others were skipped, the main button is Station map.
- The pages scroll when they do not fit. Buttons stay at the bottom. On a turned phone, the picture is at the start and the words at the end.
- For Station map, the temporary level list is used until Task 28.

- [x] **Step 1: Write the failing tests**

| Test | Expected |
|---|---|
| Level 1 without and with a draft, and Replay | story; no story; no story and the starter |
| Level 5 with 2 and with 3 blocks | badge with 2; no badge |
| Level 7 | never a badge |
| A draft that is already right, run without an edit | solved, with the right number of blocks |
| Solved, then the app is built again during the 0.8 seconds | the level is done, the next is open |
| Back during the 0.8 seconds | the list; the page does not open later |
| Two quick taps on Next, Replay, Start, and two different buttons | one thing happens |
| Level 10 with all others fixed; with level 8 skipped; level 8 fixed last | World complete; Station map; World complete |
| The next level's file is damaged | the list, with `levelBroken` |
| The language changes on the story and on the page | new texts, same page |
| 320 × 640 with 200% text, and 740 × 360, in both languages | no overflow, every button can be tapped |
| Every level's texts in both languages | fit their page |

- [x] **Step 2:** Run the tests. Expected: fail to compile.
- [x] **Step 3:** Implement. Move loading from the level list into `LevelFlow`, with its tests for Back during loading.
- [x] **Step 4:** Make pictures of the story, the completed level with and without a badge, and World complete, each in both languages. Compare them with "Level story", "Level complete" and "Station restored" in the approved screens.
- [x] **Step 5:** Run `tool/check.sh`. Expected: `All checks passed.`
- [x] **Step 6:** Commit `feat(app): add stories and completed levels`.

### Task 26: Debug, reorder and predict levels

Levels 4 and 7 already work in the level screen. This task proves it with taps, and builds level 6.

**Files:**
- Create: `app/lib/screens/predict/{predict_controller,predict_screen}.dart`
- Modify: `packages/game_scene/lib/src/workshop/{workshop_scene,workshop_view,workshop_painter}.dart`, `level_flow.dart`, `game_content.dart` (level 6 joins the list)
- Test: `packages/game_scene/test/workshop_tiles_test.dart`, `app/test/{predict_controller,predict_screen}_test.dart`, `play_levels_test.dart`

**Interfaces:**

```dart
WorkshopScene.of(RobotWorld world, {Tile? problem, Tile? picked});   // picked: marigold

WorkshopView({…, ValueChanged<Tile>? onTile, String Function(BuildContext, Tile)? describeTile});

enum PredictState { choosing, playing, right, wrong, complete }

class PredictController extends ChangeNotifier {
  PredictController({required Level level, required WorkshopController workshop, required BoltSpeed speed});
  PredictState get state;
  int get round;                             // from 1
  int get total;
  EditorController get editor;               // this round's program, always locked
  Tile? get picked;
  void pick(Tile tile);                      // only while choosing
  void check();                              // only with a picked tile
  void goOn();                               // after right or wrong
  void interrupt();                          // back to choosing; the round is not answered
  void showHint();                           // Task 27: Bolt at this round's hint place
}
```

**Decisions:**
- Each round has its own `EditorController` and its own `RunController`. The program is locked from the start. `RunController.reset` unlocks it, so `PredictController` locks it again after each reset and interruption. `PredictSession.answer` is called once, after Bolt has stopped. So leaving or hiding the app during the path loses nothing.
- **Right:** the picked tile stays marigold with the text `predictRight`. **Wrong:** the picked tile is coral, Bolt stands on the real tile, and the text is `predictWrong`. As the text says to watch again, Bolt then runs the path once more. The button says Continue and works at any time. A wrong round comes back after the others.
- **Layout:** header (Back, Hint later, Python), `roundOf`, map, question, program, and one main button. The map may use half of the height here, because there is no palette. Its 48 dp tiles are then real touch areas.
- With `onTile`, each floor tile is a button for a screen reader, with `a11yTile`, and says when it is picked.
- Wrong answers count as failed runs for the hint button (Task 27). No tidy badge. The rounds start again when the level is opened again.

- [x] **Step 1: Write the failing tests**

| Test | Expected |
|---|---|
| All three rounds right | `complete`, level 6 is done, level 7 opens |
| First round wrong, then two right | round A comes back, `round` never passes `total`, then `complete` |
| The path of each round | the same moves as the engine alone |
| Another tile before Check | only the last one is marked |
| Check without a tile | the button is off |
| After a wrong answer | the path runs once more; Continue during it opens the next round |
| Level 6 completed | no tidy badge |
| Two quick taps on Check, Continue or a tile; a tap on a tile while Bolt moves; a tap after the last round | one answer per round, no exception |
| The app is hidden while Bolt moves | choosing again, same round, not counted |
| A tap on a block or its number: at the start, after an answer, after Continue and after an interruption | the program does not change |
| Tiles at 360 × 640 in both languages | at least 48 dp, `(0, 0)` at the top left |
| A screen reader | 20 tiles with column and row, the picked one is selected, right and wrong are spoken |
| 320 × 640 with 200% text, and 740 × 360 | no overflow |
| Level 7 solved with taps in both languages | solved; the same blocks at the end; no copy or delete buttons |
| Level 4 solved with one changed direction | solved, tidy |

- [x] **Step 2:** Run the tests. Expected: fail to compile.
- [x] **Step 3:** Implement the tiles in `game_scene`, then the controller, then the screen.
- [x] **Step 4:** Make pictures of a picked tile, a right and a wrong answer in both languages. Compare them with "Predict level".
- [x] **Step 5:** Run `tool/check.sh`. Expected: `All checks passed.`
- [x] **Step 6:** Commit `feat(app): add the predict level`.

### Task 27: Hint panel

**Files:**
- Create: `app/lib/screens/level/hint_panel.dart`, `packages/block_editor/lib/src/program_view/program_picture.dart`
- Modify: `level_header.dart`, `level_screen.dart`, `predict_screen.dart`, `predict_controller.dart`, `level_flow.dart`
- Test: `app/test/{hint_panel,hint_pictures}_test.dart`, `packages/block_editor/test/program_picture_test.dart`

**Interfaces:**

```dart
/// A program to look at. As tall as its blocks, and nothing in it can be tapped.
class ProgramPicture extends StatelessWidget {
  const ProgramPicture({required Program program, required SpecRegistry specs, required EditorTheme theme});
}

Future<void> showHints(BuildContext context, {required Level level, required LevelText Function(BuildContext) text,
    required HintTracker hints, required GameContent content,
    required ValueChanged<int> onShown,      // saved at once
    required VoidCallback onTry, VoidCallback? onSkip});
```

**Decisions:**
- The hint button is in the header. During a run it pauses Bolt first; closing the panel leaves the run paused. In level 6 it is off while Bolt moves. It turns marigold when `HintTracker.glows`. A screen reader hears the same: `a11yHintReady`.
- Opening the panel shows the last hint that was opened, or the first. "Bigger hint" opens the next one. The number of opened hints is saved.
- **Example:** drawn in the panel. **Highlight:** "Try it" goes back to editing and marks the block, as a problem is marked. If it was deleted, only the text is shown. **Place:** "Try it" goes back to editing and moves the blocks, as one Undo step. **Robot:** "Try it" shows Bolt at `hintAt` in the present round, until a tile is picked.
- Closing the panel in another way only closes it. So looking at a hint again never changes the program.
- "Skip for now" follows `HintTracker.canSkip`. It saves the level as skipped, not as fixed, and opens the next level.
- A tall example scrolls inside the panel. The buttons stay in view.

- [x] **Step 1: Write the failing tests**

| Test | Expected |
|---|---|
| Two failed runs | the button glows; opening a hint ends it; two more, it glows again; after hint 3 never |
| An issue such as an empty program | does not count as a failed run |
| Hint 3 of levels 1, 2, 3, 5, 8, 9 and 10 | the example, also a Repeat with `?`; taps do nothing |
| Hint 3 of level 4, with and without the block | marked and in view; text only |
| Hint 3 of level 7 after some moves | first two blocks in place; one Undo brings back the player's order; closing with Back changes nothing |
| Hint 3 of level 6 in each round | Bolt at that round's place |
| Hint opened after a failed run | closing leaves the message; "Try it" with a change goes back to editing |
| Hint opened during a run | paused; closing keeps it paused; "Try it" with a change goes back to editing |
| Three hints and one more failed run | Skip is there, not before; the next level opens; the map shows this one as open, not fixed; not on level 10 |
| The app is built again after two hints, with the panel still open | the panel opens with hint 2 |
| The language changes with the panel open | new texts, same hint |
| 320 × 640 with 200% text, and 740 × 360, level 10 | no overflow; all buttons can be tapped |

- [x] **Step 2:** Run the tests. Expected: fail to compile.
- [x] **Step 3:** Implement.
- [x] **Step 4:** Make pictures of the first and last hint and the glowing button in both languages. Compare them with "First hint" and "Last hint".
- [x] **Step 5:** Run `tool/check.sh`. Expected: `All checks passed.`
- [x] **Step 6:** Commit `feat(app): add hints`.

### Task 28: Start, station map and navigation

**Files:**
- Create: `app/lib/screens/start/start_screen.dart`, `app/lib/screens/station_map/{station_map,map_layout,map_painter}.dart`
- Delete: `app/lib/screens/level_picker/`
- Modify: `app/lib/main.dart`, `level_flow.dart`
- Test: `app/test/{start,station_map,map_pictures}_test.dart`; the tests of the level list move to the map

**Decisions:**
- **Start:** Bolt, the name, the tagline and Play. A new player goes to level 1, with the map below it, so Back leads to the map. Everybody else goes to the map. The Settings button comes with Task 29.
- If the saved data was reset, Start shows `saveReset` once.
- **Map:** the approved path of ten places, 360 dp wide, centred, and up to 1.3 times larger on wide screens. In Arabic the path is mirrored: level 1 is on the right. It scrolls to the present level when it opens.

| Place | Looks | Tap |
|---|---|---|
| Fixed | white with its number, and a star if tidy | opens the level |
| Present: the first level that is neither fixed nor skipped. If there is none, the first skipped one | marigold with Bolt, who looks along the path to the next place | opens the level |
| Open but not fixed, after a skip | pale blue with its number | opens the level |
| Locked | dark with a lock | nothing |

- The main button plays the present level. When all are fixed there is no present level: Bolt stands at level 10, and the button is not shown.
- Titles are below the places. With large text they wrap, and the rows move apart.
- A screen reader hears the levels in order, with `levelDone`, `levelLocked` or `levelWithTitle`, and `a11yTidy` for a star.
- A damaged level shows `levelBroken` on the map and stays there.

- [x] **Step 1: Write the failing tests**

| Test | Expected |
|---|---|
| A new player taps Play, then Back twice | level 1 with its story; the map; Start |
| A returning player | the map, with the present level in view |
| Every state in the table above | looks, taps and spoken words as listed |
| Level 2 is skipped | level 3 is present; level 2 is pale blue and opens |
| Only level 8 is left, and it was skipped | level 8 is present |
| Bolt's direction at each of the ten places, in both languages | along the path; mirrored in Arabic |
| Level 1 in English and Arabic | left; right |
| Level 3 is solved and Station map tapped | level 4 is present, and the path is lit up to it |
| Two quick taps on a level, and on two levels | one level opens |
| Damaged level, damaged save | `levelBroken` on the map; `saveReset` once |
| 320 × 640 with 200% text, 740 × 360, and 800 × 1280 | no overflow, places at least 48 dp, titles do not touch |
| The whole game, levels 1–10 with taps, in both languages, from an empty storage | World complete, then the map with ten fixed levels |

- [x] **Step 2:** Run the tests. Expected: fail to compile.
- [x] **Step 3:** Implement `map_layout.dart` first: it gives the place, direction and mirrored position of each level, without widgets.
- [x] **Step 4:** Make pictures of Start, a new map, the map at level 8, and the finished map, in both languages. Compare them with "Start" and "Station map".
- [x] **Step 5:** Run `tool/check.sh`. The whole-game test is long. If it takes more than about a minute, split it by language into two files that run side by side.
- [x] **Step 6:** Commit `feat(app): add the start screen and the station map`.

### Task 29: Settings

**Files:**
- Create: `app/lib/screens/settings/{settings_screen,choice_sheet}.dart`, `app/lib/screens/shared/{white_page,setting_row}.dart`
- Modify: `app/lib/main.dart`, `start_screen.dart`, `station_map.dart`
- Test: `app/test/{settings,settings_pictures}_test.dart`

**Decisions:**
- White page, opened from Start and from the map. Rows: Bolt's speed, Less movement, Language, Number style (only while the app is in Arabic), For parents (Task 30), Erase progress.
- Speed, language and number style open a sheet. The present choice has a check mark, not only a colour. A choice works at once.
- **Language:** Same as phone, English, العربية. Each language is written in its own letters.
- Less movement is used if it is on here, or if the phone asks for it.
- **Number style** changes the app's own numbers. Python always keeps 0–9.
- **Erase** asks first. Cancel is the quiet, safe choice. After erasing, the player is on Start as a new player, and the settings are kept.

- [x] **Step 1: Write the failing tests**

| Test | Expected |
|---|---|
| Language on the settings page | texts and direction change at once, still on the same page |
| A phone in French | English |
| Same as phone, then the phone changes; English, then the phone changes | follows; stays |
| Number style | only in Arabic; ٣ in the map, header, blocks and messages; 0–9 in Python and in English |
| Speed Fast, then a level | a move takes 180 ms |
| Less movement here, on the phone, neither | on; on; off |
| Every setting, then the app is built again | kept |
| Erase, Cancel, Back and a tap outside | erased only by Erase; settings stay; level 1 is the only open one |
| Erase just after an edit in a level | the old draft does not come back, and no copy of damaged data is left |
| A screen reader | each row with its value; the switch says on or off |
| 320 × 640 with 200% text, and 740 × 360 | no overflow, rows at least 48 dp |

- [x] **Step 2:** Run the tests. Expected: fail to compile.
- [x] **Step 3:** Implement.
- [x] **Step 4:** Make pictures of the page, a sheet and the question in both languages. Compare them with "Settings".
- [x] **Step 5:** Run `tool/check.sh`. Expected: `All checks passed.`
- [x] **Step 6:** Commit `feat(app): add settings`.

### Task 30: Parents' page and grown-up check

**Files:**
- Create: `app/lib/screens/parents/{parents_page,grown_up_check,number_question}.dart`, `app/lib/wiring/outside_links.dart`
- Test: `app/test/{parents,number_question}_test.dart`

**Interfaces:**

```dart
final class NumberQuestion {
  NumberQuestion.random(Random random, {NumberQuestion? previous});   // 12–19 × 6–9, not the previous one
  bool accepts(String answer);               // reads 0–9 and ٠–٩
}

/// Null until you give the addresses. The row is then not shown.
abstract final class OutsideLinks { static const Uri? privacyPolicy; static const Uri? contact; }

typedef OpenLink = Future<bool> Function(Uri link);   // false when nothing can open it
```

**Decisions:**
- White page with the three texts, then Privacy policy, Contact us and Licences. Licences is Flutter's own list, which already has the five typefaces. It needs no question, because it stays in the app.
- The question is a sheet with a number field and the phone's number keys. A wrong answer empties the field and gives a new question. Each link asks again.
- The sum is always written from left to right.
- A link opens in the phone's own browser or mail app, with `LaunchMode.externalApplication`. Without it, web pages open inside RoboFix. If none opens, the page shows `linkFailed` with the address, which can be selected and copied.

- [x] **Step 1: Write the failing tests**

| Test | Expected |
|---|---|
| 1,000 questions | both numbers in range, never the same question twice in a row |
| The right answer in both digit styles, with spaces; empty; wrong; very long | accepted; the others are not, without an exception |
| Right, wrong, Cancel, Back | the link opens once; new question and `gateWrong`; nothing; nothing |
| Two quick taps on Continue | one link |
| The way a link opens | `externalApplication` |
| Nothing can open the link | `linkFailed` with the address |
| Without addresses | the rows are not shown |
| Licences | all five typefaces |
| The number keys are open at 360 × 640 with 200% text | the question, field and buttons can be reached |

- [x] **Step 2:** Run the tests. Expected: fail to compile.
- [x] **Step 3:** Implement.
- [x] **Step 4:** Make pictures of the page and the question in both languages. Compare them with "For parents" and "Grown-up check".
- [x] **Step 5:** Run `tool/check.sh`. Expected: `All checks passed.`
- [x] **Step 6:** Build the release app without signing it for the store, and check with `aapt2 dump permissions` that `android.permission.INTERNET` is not listed.
- [x] **Step 7:** On the emulator in airplane mode: play from Start to the map after level 2 in Arabic, change the settings, erase, and open the parents' page. Save pictures.
- [x] **Step 8:** Commit `feat(app): add the parents' page`.
- [x] **Step 9:** One independent review of Tasks 23 to 30. Fix what matters with tests that fail first.
- [ ] **Step 10: [You]** Give the address of the privacy policy and a contact address. They can also come later: nothing else waits for them, only the store release does.

### Task 31: Arabic review

- [x] **Step 1:** Write `tool/arabic_review.dart`. It makes `docs/content/arabic-review.md`: every text in English and Arabic side by side, grouped by screen, with an empty column for corrections. Test: every key of the `.arb` and level text files is in it once.
- [ ] **Step 2: [You]** Ask an Arabic-speaking teacher or parent to play the game in Arabic and fill in the column. Texts written since the last check are marked: all `a11y…` texts, which only screen readers say.
- [ ] **Step 3:** Put the corrections into the `.arb` and level text files. Run `tool/check.sh`, compare the Arabic pictures again, and commit `fix(app): correct the Arabic wording`.

**New texts in M4,** for screen readers:

| Key | English | Arabic |
|---|---|---|
| `a11yTidy` | tidy code | برنامج مرتّب |
| `a11yHintReady` | Hint. A new hint can help | تلميح. يوجد تلميح قد يساعد |

# M5. Quality

**Finish line:** `while` is added by changing only `block_packs`, block appearance and text.

- **Task 32: Sound.** `app/lib/audio/`. Effects for tap, place, step, repair, bump and solved, plus quiet music. **[You]** approve the sounds and their licences. Test: settings turn each off; audio stops when the app is hidden; other apps' music is not stopped by effects.
- **Task 33: Accessibility.** Test: every control is at least 48 dp and has a label; level 1 can be solved with TalkBack; text contrast is at least 4.5; **all screens work at 200% text size.**
- **Task 34: Tablets and window shapes.** Side-by-side layout when the shortest side is at least 600 dp in landscape: workshop at the start, program at the end. New Android versions ignore a portrait lock on large screens, so **rotation and split screen must work.**
- **Task 35: Extension test.** On a separate branch, add `core.while` with its Python, appearance and text. Pass if `git diff --stat` shows no change in `program_model`, `execution_engine`, `block_editor` or `game_scene`. Keep the branch for World 2.
- **Task 36: Release safety.** App icon and start screen; `allowBackup="false"` and backup rules that exclude cloud backup; package list checked against the Families policy. Test: `aapt2 dump permissions app-release.apk` does not list `android.permission.INTERNET`; the full game works in airplane mode.

# M6. Children's playtest

**Finish line:** the biggest problems are fixed and tested again.

- **Task 37: [You] Run the playtest.** 5–8 children aged 8–11, some in Arabic and some in English, with written permission from parents. Record no names or videos. Watch silently; note where each child stops, asks or smiles.
- **Task 38: Fix and test again.** Success, from the specification: a new player solves level 1 without an adult, and most children finish level 5 and want to continue. If level 9 or 10 is too hard, add practice levels as data files.

# M7. Store release

**Finish line:** Google grants production access.

- **Task 39: [You] Account and name.** Create the Play Console account, check the name is free in both languages, publish the privacy policy, and confirm the application id. Start finding at least 15 testers during M4.
- **Task 40: Signed release.** Upload key kept outside the repository and backed up by you; app bundle built from a tagged commit; the target API level meets Google Play's rule on that day (at least 36 now).
- **Task 41: Store page.** Title, description and screenshots in both languages; Data safety form; content rating; target ages 8–15 with the Families declaration. **[You]** submit the forms.
- **Task 42: [You] Closed test.** At least 12 testers for 14 days in a row, then request production access.

---

## Where each part of the specification is built

| Specification | Tasks |
|---|---|
| 3 Architecture | 1, 21, 22 |
| 4.1 Program model · 4.2 Blocks · 4.3 Engine | 3–5 · 4, 6, 9, 15 · 7 |
| 4.4 Levels · 4.5 Saved data | 10–12 · 23, 24 |
| 5.1–5.4 Blocks, editing, validation, messages | 4, 5, 9, 11, 14–18, 22 |
| 5.5 Accessibility · 5.6 Future additions | 15, 26, 33 · 7, 35 |
| 6 Screens · 6.1 Look · 6.2 Arabic | 22, 25–30 · 13, 15, 19 · 13, 15, 18, 28, 29, 31, 34 |
| 7 Levels and hint rules | 11, 12, 26, 27 |
| 9 Error handling | 7, 23, 24, 28 |
| 10 Testing · 12 Milestones | every task · M0–M7 |
