# RoboFix Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build and release RoboFix, an offline Android puzzle game in Arabic and English that teaches programming to ages 8–15.

**Architecture:** The player's program is an immutable tree of generic nodes. Five pure Dart packages hold the program, engine, blocks, robot rules and levels; two Flutter packages draw the editor and the workshop; one app connects them. The engine returns events and never waits for animations.

**Tech Stack:** Flutter 3.50.4 (Dart 3.14.4), Flame, shared_preferences, audioplayers, url_launcher, Android.

**Spec:** [2026-12-22-robofix-design.md](../specs/2026-12-22-robofix-design.md). Screens: [English](../specs/2026-12-22-robofix-screens.html), [Arabic](../specs/2026-12-22-robofix-screens-ar.html).

## How this plan is organised

- **Part A (M0 and M1)** is ready to build: every step is written out.
- **Part B (M2 to M7)** lists every task with its main tests, the names other tasks rely on, and a finish line for each milestone. Before each milestone starts, its tasks are expanded into steps like Part A. The M0 drag test can change how the editor works, so writing those steps now would be guesswork.
- **[You]** marks work that needs a person: a phone, an account, a decision or a reviewer.
- M1 has no screens, so it can be built while the M0 phone test is waiting. **M2 must not start until the M0 gate passes.**

## Global Constraints

- Dart SDK `^3.14.0`. Flutter `3.50.4` stable. Android only.
- Outside packages in the app: `flame ^1.38.2`, `shared_preferences ^2.5.6`, `audioplayers ^6.8.1`, `url_launcher ^6.3.3`. Nothing else without asking.
- Material widgets come from Flutter's own package: `import 'package:material_ui/material_ui.dart'` (`material_ui ^1.1.0`). The old `package:flutter/material.dart` is deprecated in Flutter 3.50. Add `material_ui` to `block_editor` when M2 starts.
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
| `game_scene` | `flutter`, `flame`, `robot_world`, `execution_engine` | – |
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

### Task 13: Text, digits, fonts and icons
- **Files:** `packages/game_scene/lib/src/vector_art.dart`, `app/lib/l10n/`, `app/l10n.yaml`, `app/lib/theme/{app_theme,app_colors,number_style}.dart`, `app/assets/fonts/`
- **Produces:** `AppText` (generated); `enum NumberStyle { western, arabic }`; `String showDigits(String, NumberStyle)`; `String fill(String, Map<String, Object>, NumberStyle)`; `List<LabelPart> splitLabel(String)`; `VectorArt.load(bundle)`, `VectorPicture` (paints M, L, C and Z commands) and `VectorIcon`.
- **Decisions:** `preferred-supported-locales: [en]`, because Flutter otherwise falls back to Arabic (alphabetical order). Latin fonts come first, with Droid Arabic Kufi or Noto Sans Arabic UI as `fontFamilyFallback`. Use the unmodified `.otf` and `.ttf` files and add their licence texts to the licences page.
- **Main tests:** a French phone shows English; an `ar_EG` phone shows Arabic; both files have the same keys and tokens; `blockRepeat` is «كرّر [count]» with chip «مرتين» for 2 and «كرّر [count] مرات» for 3–9; `showDigits` turns «المستويين 8 و9» into «المستويين ٨ و٩»; no `[token]` is ever left on screen; every picture and icon matches the approved art; back, next, undo, redo and outside-link icons mirror in Arabic, and turn and Run icons do not.

### Task 14: Editor controller
- **Files:** `packages/block_editor/lib/src/controller/editor_controller.dart`
- **Produces:** `EditorController extends ChangeNotifier` with `program`, `selectedId`, `activeId`, `problemId`, `isLocked`, `isDragging`, `refusal`; `addFromPalette(type)`, `applyMoves(List<({String nodeId, BodyTarget to})>)` as one undo step, `moveSelectedUp/Down`, `duplicateSelected`, `deleteSelected`, `setField`, `cycleChoice`, `setCondition`, `undo`, `redo`, `startOver`.
- **Main tests:** a new block becomes selected, so tapping Repeat then Move puts Move inside; every edit is ignored while locked; `startOver` can be undone; a refused edit changes nothing and sets `refusal`; `cycleChoice` skips values the level does not allow.

**From the Part A review:** always create ids with `IdSource.after(program, reserved: <ids of the level's starter>)`. Otherwise a deleted starter block's id is used again, and the level 4 hint outlines the wrong block.

### Task 15: Drawing blocks
- **Files:** `packages/block_editor/lib/src/program_view/`, `lib/src/theme/{block_appearance,editor_theme}.dart`, `app/lib/blocks/block_appearances.dart`
- **Produces:** `BlockAppearance({icon, color, label, paletteLabel, meaning})`, where the last three are functions of the block and current language; `EditorTheme`, which the app passes in and which holds every colour, text style, icon builder (grip, bin, copy, up, down) and text the editor needs; `ProgramView`.
- **Decisions:** `block_editor` never imports the app's text or `game_scene`; its own tests use a small fake `EditorTheme`. `meaning` uses the `mean…` texts, and `blockRepeat` with the number filled in for Repeat.
- **Main tests:** all eight blocks have an appearance; pictures of the level 10 program at 360 dp in both languages match the approved designs; the nesting edge is on the reading side; at 200% text size nothing is cut off; the widget contains no block type name (searched in the source); screen readers hear `a11yBlock`.

### Task 16: Editing by tapping
- **Files:** `lib/src/palette/palette.dart`, `lib/src/program_view/{block_toolbar,number_picker,condition_picker}.dart`
- **Main tests:** all level solutions are built using taps only, in both directions; the number picker offers 2–9; level 9's condition picker offers only "path ahead"; reorder levels show no delete or copy.

### Task 17: Editing by dragging
- **Files:** `lib/src/drag/`
- **Main tests:** all level solutions are built with real drag gestures, in both directions; swiping the palette sideways never lifts a block; swiping the program scrolls it; dropping on the bin deletes; a refused drop returns the block; **a second finger cannot start another drag; an interrupted drag changes nothing.**
- Follows `docs/decisions/0001-drag-interaction.md`.

### Task 18: Python panel
- **Files:** `lib/src/code_panel/code_panel.dart`
- **Main tests:** tapping a line selects its block and the other way round; code is left to right in Arabic; Arabic meanings appear under each line and are hidden in English; digits in code stay 0–9.

# M3. Playable level

**Finish line:** levels 1–5 can be played from start to finish in Arabic and English.

### Task 19: Art and workshop drawing
- **Files:** `packages/game_scene/lib/src/{workshop_game,workshop_view,workshop_controller}.dart`
- **Consumes:** `VectorPicture` from Task 13.
- **Produces:** `WorkshopController.show(RobotWorld)`; `WorkshopView`, which receives its screen-reader texts (`a11yBolt`, `a11yTile`) from the app.
- **Main tests:** level 3's map is identical in Arabic and English; Bolt faces the right way for all four directions.

### Task 20: Animation
- **Produces:** `Future<void> WorkshopController.animate(ExecutionEvent, RobotWorld after, Duration)`; `bool lessMovement`. A new room uses `show`.
- **Decisions:** one command takes 700 ms (slow), 400 ms (normal) or 180 ms (fast); a step that only highlights takes half. A bump moves Bolt a quarter tile and back. Less movement uses fades.
- **Main tests:** the future completes once; showing a new world during an animation ends it cleanly.

### Task 21: Run controller
- **Files:** `app/lib/screens/level/run_controller.dart`
- **Produces:** `RunController extends ChangeNotifier`: `RunState { editing, running, paused, solved, failed }`, `run()`, `step()`, `reset()`, `previewRoom(int)`, `LevelFailure? failure`.
- **Main tests:** validation problems stop the run and mark the block; Step pauses a run; Reset during an animation leaves nothing moving; **tapping Run twice starts one run; when Android pauses the app, the run stops and the level returns to editing.**

### Task 22: Level screen
- **Files:** `app/lib/screens/level/`, `app/lib/wiring/`
- **Main tests:** map at most 40% of the height; the active block scrolls into view; messages match spec section 5.4 in both languages; Back closes a panel first; **changing the window size during editing or running keeps everything.** Full-app test: finish levels 1 and 5 with real touches, in both languages.

# M4. Complete game

**Finish line:** a new player can go from Start to level 10 offline in either language, and an Arabic speaker has checked the wording.

### Task 23: Saved progress
- **Files:** `app/lib/progress/`
- **Produces:** `abstract interface class ProgressRepository { Future<LoadResult> load(); Future<void> save(Progress p); Future<void> clear(); }`; immutable `Progress`, `LevelProgress`, `Settings`; `ProgressStore extends ChangeNotifier` with `isUnlocked(levelId)`.
- **Main tests:** damaged data is copied to `robofix.save.damaged` and the player sees `saveReset`; `unknownBlock`, `badField`, `wrongKind` or `notAllowed` discards only that draft, while `emptyCondition` and `emptyProgram` are normal unfinished work and are kept; a sample file for every save version is kept and still loads; erase clears progress but keeps language and settings; no name, age or identifier is saved.

### Task 24: Saving work in progress
- **Main tests:** the draft is saved within one second of an edit and whenever Android hides the app; **after a kill during a run, the program is back in editing state;** switching language keeps the draft.

### Task 25: Story, completion and world complete
- **Main tests:** tidy badge only at or below the tidy number; finishing unlocks the next level; level 10 leads to World complete; **tapping Next twice opens one level.**

### Task 26: Debug, reorder and predict levels
- **Main tests:** level 7 can be solved without losing a block; level 6 accepts taps on tiles, shows Bolt's real path, and brings back wrong rounds; tiles are announced with `a11yTile`.

**From the Part A review:** ignore taps on tiles while Bolt's path is playing and after the last round. A second fast tap would answer the next round, and `PredictSession.answer` throws when all rounds are done. Add a double-tap test.

### Task 27: Hint panel
- **Main tests:** all four visual kinds work; one Undo reverses level 7's hint; a deleted block falls back to text; "Skip for now" follows `HintTracker` and does not mark the level fixed.

### Task 28: Start, station map and navigation
- **Main tests:** a new player goes straight to level 1; Arabic shows level 1 on the right with Bolt facing the next level; locked levels do nothing; an invalid level shows `levelBroken` and returns to the map.

### Task 29: Settings
- **Main tests:** language changes at once and mirrors the layout; "Same as phone" follows the phone; number style appears only in Arabic; Erase asks first.

### Task 30: Parents' page and grown-up check
- **Main tests:** links open only after a correct answer; a wrong answer gives a new question; if no browser opens, the address is shown.
- **[You]** Provide the privacy policy address and contact address.

### Task 31: [You] Arabic review
- An Arabic-speaking teacher or parent reads every text inside the running app. Corrections go into the `.arb` and level text files.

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
