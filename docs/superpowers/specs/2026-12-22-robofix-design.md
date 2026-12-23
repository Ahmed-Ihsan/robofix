# RoboFix: design specification

- **Status:** approved on 2026-12-22. No implementation has started. Small gaps found while planning are listed in section 14.
- **Date:** 2026-12-22
- **Screen designs:** [English](2026-12-22-robofix-screens.html) and [Arabic, right to left](2026-12-22-robofix-screens-ar.html)
- **Name:** "RoboFix" is a working title. Check that a name is free before publishing.

## 1. Goal

A public, offline Android puzzle game that teaches programming to ages 8–15. Players fix broken machines by programming a robot called Bolt. They start with blocks and move toward real Python.

**Agreed so far**

- Public product, mobile app first, built with Flutter.
- Our own lightweight block editor, not Blockly.
- Drag-and-drop, tap-to-add and reordering.
- Program model independent of the UI. Execution engine separate from the editor and the game.
- Offline-first, with no backend.
- Arabic and English are both in the first release.
- Easy to extend without major refactoring.

**The MVP succeeds if**

- A new player solves level 1 without help from an adult.
- Most playtest children aged 8–11 finish level 5 and want to continue.
- The whole app works in airplane mode.
- The complete game can be played in Arabic and in English.
- A new block type can be added without editing the model, engine core, or editor core (section 5.6).

## 2. Decisions made for you

Change any of these during review.

| # | Decision | Reason |
|---|---|---|
| D1 | Android first; iPhone later | You work on Linux; iPhone builds need a Mac |
| D2 | MVP contains Explorer mode (blocks) and a read-only Python view. Coder mode comes next | Proves the core game before doubling the editing work |
| D3 | Arabic and English in the first release (**confirmed**). The app follows the phone's language, uses English for any other language, and lets players switch in Settings | Right-to-left layouts are built from the start, not added later |
| D4 | "Conditional" levels run the same program in several rooms | Without this, children can solve them without using `if` |
| D5 | No points, coins or leaderboards. Only "Fixed" and "Tidy code" | Simple, and leaves attention on the puzzle |
| D6 | Android cloud backup is turned off | Keeps the promise "progress stays on this device" true. Cost: progress is lost when changing phone |
| D7 | The release app does not request the internet permission | Android itself then enforces offline use |

## 3. Architecture

### 3.1 The main idea

The player's program is plain data. Everything else reads that data or changes it through one set of edit operations.

```mermaid
flowchart TD
    APP[app: screens, navigation, wiring]
    ED[block_editor: Flutter widgets]
    SC[game_scene: Flame drawing]
    LK[level_kit: levels, goals, hints]
    BP[block_packs: block behaviour]
    RW[robot_world: grid rules]
    EE[execution_engine: runs programs]
    PM[program_model: the AST]

    APP --> ED & SC & LK & BP
    ED --> PM
    SC --> RW & EE
    LK --> RW & EE & PM
    BP --> RW & EE & PM
    RW --> EE
    EE --> PM
```

Arrows mean "depends on". Each box is a separate Dart package that declares what it may use. The `depend_on_referenced_packages` lint rule, treated as an error in the automatic checks, blocks any undeclared import. `program_model`, `execution_engine`, `block_packs`, `robot_world` and `level_kit` are pure Dart: they contain no Flutter code and can be tested without a phone.

### 3.2 Component responsibilities

| Package | Responsible for | Must not know about |
|---|---|---|
| `program_model` | Program tree, block specifications, edit operations, validation, saving as JSON, text view of code | Flutter, running, robots, levels |
| `execution_engine` | Running a program step by step, reporting events, step limit | Flutter, blocks on screen, Flame, robot rules |
| `block_packs` | The meaning of each block: specification, execution, Python text | Flutter, Flame, levels |
| `robot_world` | Grid, walls, robot position, repairs, and the robot's commands and questions. Pure rules, no drawing | Flutter, Flame, the program tree |
| `level_kit` | Level files, goals, hints, checking results, and `LevelRunner`, which plays a program through every room | Flutter, Flame |
| `block_editor` | Showing and editing a program by touch; read-only code view | Running programs, robots, levels |
| `game_scene` | Drawing and animating the world with Flame | The program tree, the editor |
| `app` | Screens, navigation, sound, saved progress, connecting everything | Nothing: this is the only place that sees all parts |

### 3.3 What happens when the player taps Run

```mermaid
sequenceDiagram
    participant P as Player
    participant R as RunController (app)
    participant K as LevelRunner (level_kit)
    participant E as execution_engine
    participant W as robot_world
    participant S as game_scene
    participant B as block_editor
    P->>R: Run
    R->>R: validate program
    loop until finished or failed
        R->>K: step()
        K->>E: step()
        E->>W: perform(command) or query(question)
        W-->>E: result
        E-->>K: events
        K-->>R: events, plus room changes
        R->>B: highlight current block
        R->>S: play animation
        S-->>R: animation finished
    end
    R->>P: success, or a friendly reason
```

The engine never waits for animations. `RunController` asks for the next step when the animation ends. As a result:

- **Step** is one call to `step()`, and **Run** is repeated calls.
- Speed only changes animation length.
- Tests run a complete level instantly, without drawing anything.

**Levels with several rooms.** `LevelRunner` owns this, so the engine only ever sees one world:

- Run plays the rooms in order. Each room starts with a fresh world and a fresh execution of the same program.
- The level stops at the first room that fails and shows that room. It is solved only when every room passes.
- With Step, the step after a room is finished opens the next room. The following step runs its first block.
- Reset returns to room 1. While editing, tapping a room's label previews that room.

## 4. Core contracts

These are interface sketches for review, not final code.

### 4.1 Program model (AST)

```dart
class Program {
  final int schemaVersion;
  final List<Node> body;         // the main program
  final List<Node> definitions;  // empty in MVP; used later for functions
}

class Node {
  final String id;                        // stable, used for highlighting
  final String type;                      // for example "robot.move"
  final Map<String, Object> fields;       // simple settings: {"count": 3}
  final Map<String, Node?> inputs;        // plugged-in values: {"condition": node}
  final Map<String, List<Node>> bodies;   // nested blocks: {"then": [...]}
}
```

- **Immutable:** each edit returns a new `Program`. Undo and redo are then just a list of earlier programs.
- **Generic nodes, not one class per block:** a class per block gives stronger compile-time checks, but each new block would change the editor, engine, saving and code view. Generic nodes avoid that. The cost is weaker checking, which the validator and the automatic tests in section 10 cover.

**Edit operations**, shared by drag, tap and the future Coder mode:

```dart
insert(program, node, Target)
move(program, nodeId, Target)       // refuses to move a block into itself
remove(program, nodeId)
duplicate(program, nodeId)          // gives every copied node a new id
setField(program, nodeId, name, value)

// Target is either a position in a body, or an input socket.
BodyTarget(parentId, bodyName, index)
InputTarget(parentId, inputName)
```

### 4.2 Block specification and registry

```dart
class BlockSpec {
  final String type;               // "core.repeat"
  final BlockKind kind;            // statement, value, definition
  final String category;           // motion, action, loop, decision
  final List<FieldSpec> fields;    // type, limits, default
  final List<InputSpec> inputs;    // accepted value type: boolean, number...
  final List<BodySpec> bodies;     // names of nested areas
}
```

A **block pack** registers related blocks. Each block has four small parts:

| Part | Lives in | Purpose |
|---|---|---|
| `BlockSpec` | `block_packs` | What the block contains |
| `BlockExecutor` | `block_packs` | What it does |
| `CodeEmitter` | `block_packs` | How it looks as Python |
| `BlockAppearance` | `app` (the type is defined by `block_editor`) | Icon, colour and translated label |

```dart
abstract class BlockExecutor {
  Outcome resume(Frame frame);   // called again after each outcome completes
}

sealed class Outcome {}
class Perform  extends Outcome { final WorldCommand command; }  // act in the world
class Ask      extends Outcome { final WorldQuery question; }   // answer arrives in frame.received
class Evaluate extends Outcome { final String inputName; }      // run a plugged-in value
class RunBody  extends Outcome { final String bodyName; }       // run nested blocks
class Done     extends Outcome { final Value? value; }          // finished

abstract class CodeEmitter {
  void emit(Node node, CodeWriter out);  // out.line(), out.input(), out.body()
}

class BlockAppearance {
  final Widget Function(Color color, double size) icon;  // drawn from our own art
  final Color color;
  // Functions of the block and the current language. Translations may reorder the parts.
  final String Function(BuildContext, Node) label;       // "Repeat [count] times"
  final String Function(BuildContext) paletteLabel;      // "Repeat"
  final String Function(BuildContext, Node, CodeRole) meaning;  // shown under Python
}
```

A `Frame` holds the node, a `stage` number the executor may use to remember its place, the last `received` value and local variables. Two examples show why new loops need no engine change:

```dart
// core.repeat
Outcome resume(Frame f) =>
    f.stage++ < f.node.count ? RunBody('body') : Done();

// core.while, a future block
Outcome resume(Frame f) {
  if (f.stage == 0) { f.stage = 1; return Evaluate('condition'); }
  f.stage = 0;
  return f.received.isTrue ? RunBody('body') : Done();
}
```

The base types `WorldCommand` and `WorldQuery` belong to the engine. Concrete ones, such as `MoveForward` and `IsPathClear`, belong to `robot_world`. The robot block pack uses them; the core pack (repeat, if) does not know robots exist.

The editor draws any block from its specification and appearance. It has no special code for `repeat` or `if`. A test fails if any registered block lacks one of its four parts.

### 4.3 Execution engine

```dart
abstract class WorldPort {
  CommandResult perform(WorldCommand command);  // may change the world
  Value query(WorldQuery question);             // never changes the world
}

class Execution {
  ExecutionStatus get status;     // ready, running, finished, failed
  List<ExecutionEvent> step();    // runs exactly one visible step
}
```

**Events:** `BlockStarted`, `ConditionChecked`, `WorldChanged`, `ProgramFinished`, `ProgramFailed(reason, nodeId)`.

- **Explicit stack:** the engine keeps its own stack of frames instead of using nested Dart calls. This allows pausing at any block. Values such as conditions also use frames, which prepares for functions that return values.
- **Local variables:** each frame has a place for them. It is unused until variables are added.
- **Visible step:** starting a statement or checking a condition. The engine does hidden work, such as leaving a loop, without stopping.
- **Questions:** a statement may also ask the world something. This is hidden work and creates no event.
- **Step limit:** the run stops after 2,000 `resume` calls, so even an empty endless loop ends.
- **World independence:** the engine only knows `WorldPort`. A drawing or music world could replace the robot world later.

### 4.4 Level format

Levels are JSON files bundled in the app. Text is stored separately for translation.

```json
{
  "schemaVersion": 1,
  "id": "w1_l05",
  "task": "build",
  "concept": "repeat",
  "textKey": "w1_l05",
  "rooms": [
    { "map": ["S.....D"], "facing": "east" }
  ],
  "goals": ["all_repaired", "at_dock"],
  "palette": ["robot.move", "core.repeat"],
  "maxBlocks": 3,
  "tidyBlocks": 2,
  "starter": { "schemaVersion": 1, "body": [], "definitions": [] },
  "hints": [
    {},
    {},
    {
      "show": {
        "kind": "example",
        "program": {
          "schemaVersion": 1, "definitions": [],
          "body": [
            {
              "id": "h1", "type": "core.repeat",
              "bodies": { "body": [{ "id": "h2", "type": "robot.move" }] }
            }
          ]
        }
      }
    }
  ],
  "solution": {
    "schemaVersion": 1,
    "definitions": [],
    "body": [
      {
        "id": "n1", "type": "core.repeat", "fields": { "count": 6 },
        "bodies": { "body": [{ "id": "n2", "type": "robot.move" }] }
      }
    ]
  }
}
```

**Task types:** `build`, `debug`, `reorder` and `predict`. A task type sets the starting state and which controls are available. All of them share the same editor, engine and scene.

**Limiting choices:** a palette entry can also be an object. Level 9 uses this one, so only "ahead" is offered:

```json
{ "type": "robot.path_clear", "allow": { "direction": ["ahead"] } }
```

**Visual hints:** `show` has one of four kinds.

| Kind | Effect | Used in |
|---|---|---|
| `example` | Shows a partial program inside the hint panel | Levels 1, 2, 3, 5, 8, 9, 10 |
| `highlight` | Outlines a starter block by its id. If the player deleted it, only the text is shown | Level 4 |
| `place` | Moves named blocks to named positions in the player's program, wherever they are now. One Undo reverses it | Level 7 |
| `robot_at` | Shows Bolt at the current round's `hintAt` | Level 6 |

**Predict levels** use `rounds` instead of goals, palette, limits, starter and solution:

```json
{
  "schemaVersion": 1,
  "id": "w1_l06",
  "task": "predict",
  "concept": "repeat",
  "textKey": "w1_l06",
  "rooms": [{ "map": [".....", "S....", ".....", "....."], "facing": "east" }],
  "rounds": [
    {
      "answer": [2, 3],
      "hintAt": { "tile": [2, 1], "facing": "south" },
      "program": {
        "schemaVersion": 1, "definitions": [],
        "body": [
          {
            "id": "n1", "type": "core.repeat", "fields": { "count": 2 },
            "bodies": { "body": [
              { "id": "n2", "type": "robot.move" },
              { "id": "n3", "type": "robot.move" },
              { "id": "n4", "type": "robot.turn", "fields": { "direction": "right" } }
            ] }
          }
        ]
      }
    }
  ],
  "hints": [{}, {}, { "show": { "kind": "robot_at" } }]
}
```

This example is shortened. The real level has three rounds. Each round has its own `hintAt`, because Bolt is in a different place after one repeat.

**Text:** `textKey` finds the level in the text file, which holds its title, story, three hints and what was learned. Hint 1 in the level uses hint text 1, and so on.

### 4.5 Saved data

One versioned JSON document stored with `shared_preferences`:

- Completed levels, tidy badges and hints used.
- The latest unfinished program for each level.
- Settings: sound, speed, reduced motion, language and number style.

The app accesses it through a `ProgressRepository` interface. Another storage method can be added later without changing screens. No names, ages or identifiers are stored.

## 5. Block system

### 5.1 MVP block types

Eight types: six statements and two conditions.

| Type | Player sees | Settings and slots | Python view | Fails when |
|---|---|---|---|---|
| `robot.move` | Move forward | None | `robot.move()` | A wall or map edge is ahead |
| `robot.turn` | Turn ↰ / ↱ | `direction`: left, right, default right | `robot.turn_left()` or `robot.turn_right()` | Never |
| `robot.repair` | Repair | None | `robot.repair()` | Nothing on this tile is broken |
| `core.repeat` | Repeat **3** times | `count`: 2–9, default 3; body `body` | `for step in range(3):` | Never |
| `core.if` | If ◇ | input `condition`; body `then` | `if ...:` | Condition is empty (caught before running) |
| `core.if_else` | If ◇ / Else | input `condition`; bodies `then`, `else` | `if ...:` / `else:` | Condition is empty (caught before running) |
| `robot.path_clear` | Path ahead is clear? | `direction`: ahead, left, right | `robot.path_ahead()`, `path_left()`, `path_right()` | Never |
| `robot.on_broken` | On a broken machine? | None | `robot.on_broken()` | Never |

- An empty body is allowed. The Python view shows `pass`.
- Only statements count toward block limits. Conditions do not.
- Nesting is limited to three levels so blocks fit on a phone. The main program is level 1. A block that holds others can sit at level 1 or 2, so there is always room inside it.
- A level can limit the choices in a setting. For example, level 9 offers only "ahead".

### 5.2 Editor interactions

| Action | Result |
|---|---|
| Tap a palette block | Adds it after the selected block. If a container is selected, adds it at the end inside. If nothing is selected, adds it at the end |
| Drag a palette block upward | Places it at the highlighted position |
| Drag a program block by its handle | Moves it with everything inside |
| Long-press a program block | Also starts dragging, without needing the handle |
| Drag a block to the palette area | Deletes it. The palette turns into a bin while dragging |
| Tap a program block | Selects it and shows: move up, move down, duplicate, delete |
| Tap a number | Opens a small number picker, with no keyboard |
| Tap the arrow on a Turn block | Switches between left and right. The same action is in the toolbar |
| Tap a tool in the toolbar | Moves up, moves down, copies, deletes or turns the selected block. The toolbar is a fixed row between the program and the palette, so quick taps always hit the same tool. It is always shown, and its tools are disabled when nothing is selected or the program runs. (Changed 2026-12-23. The approved screen pictures still show it below the block) |
| Tap a condition slot | Opens a picker with the available conditions. Conditions are not in the palette, which saves space |
| Drag a condition | Moves it to another slot, or to the bin |
| Undo / Redo | Reverses or repeats any edit |
| Start over ⟲ | Restores the level's original program. Undo can reverse it, so no confirmation is needed |

- Swiping sideways scrolls the palette, and dragging upward lifts a block. Swiping up or down on the program scrolls it, so moving a block needs its handle or a long press.
- In `reorder` levels, delete and duplicate are turned off and there is no bin, so no block can be lost.
- Palette tiles show an icon above a short label. Six fit across a phone. With more, the palette scrolls.
- The map uses at most 40% of a phone screen. Long programs scroll, and during a run the current block is always scrolled into view.
- The program scrolls automatically when a dragged block nears its edge.
- Editing is locked while a program runs. Reset unlocks it and returns Bolt to the start.
- Pressing Step during a run pauses it, then moves one block at a time.

### 5.3 Validation before running

The program does not start if it is empty, has an empty condition slot, or uses blocks the level does not allow. The problem block shakes gently and shows a short message. Block and nesting limits are enforced while editing.

### 5.4 Friendly failure messages

| Reason | Message |
|---|---|
| Hit a wall | "Bump! Something is in the way here." |
| Nothing to repair | "Nothing to repair here. Check where Bolt is standing." |
| Finished, repairs left | "Good try! One machine still needs fixing." |
| Finished, not at the dock | "Everything works! Now bring Bolt to the dock." |
| Worked in one room only | "It works in room 1. Now make it work in room 2 too." |
| Too many steps | "Bolt is going round in circles! Check your loop." |

If several apply, use the first match: too many steps, worked in an earlier room, hit a wall or nothing to repair, repairs left, not at the dock. The block that caused the problem is outlined in every case.

Messages describe what happened. They never say "wrong" or give away the answer.

### 5.5 Accessibility

- Touch targets are at least 48 dp.
- Blocks use icon, label and colour together, never colour alone.
- Every drag action has a tap alternative.
- Screen readers announce each block's position and nesting.
- Reduced motion replaces movement with quick fades.
- Code always reads left to right, even in Arabic. Workshop maps are never mirrored; the station map path is (section 6.2).

### 5.6 How future additions fit

| Addition | What you add | What stays unchanged |
|---|---|---|
| New robot command, such as `robot.jump` | Block parts, one world rule, one animation | Model, engine core, editor |
| New condition | Block parts, one world question | Model, engine core, editor, scene |
| `while` loop | Block parts only | Everything else |
| Variables | New blocks and a variable picker; uses the existing place for local variables | Program structure, scene |
| Functions | Definition and call blocks, an editor tab for definitions, and one new `Outcome` for `return` | Program structure, scene, existing blocks |
| `break` | One block and one new `Outcome` for leaving a loop early | Everything else |
| Coder mode | A new editing view using the same edit operations | Model, engine, levels, scene |
| JavaScript view | A second set of `CodeEmitter`s | Everything else |
| New world type | A new `WorldPort` and scene | Model, engine, editor |
| More levels | JSON and text files | All code |
| Level maker | A screen that writes the same level format | Engine, editor, scene |
| Cloud saving | A second `ProgressRepository` | Screens and game logic |

**Known limits:** free-typed Python would need a parser that turns text into the same tree. Programs that run at the same time or react to events would need engine work. Neither is planned.

## 6. Screens and navigation

See the [visual screen designs](2026-12-22-robofix-screens.html).

```mermaid
flowchart LR
    ST[Start] -->|first time| L[Level]
    ST -->|returning player| M[Station map]
    M --> L
    L -->|solved| C[Level complete]
    C -->|next| L
    C -->|after level 10| W[World complete] --> M
    C --> M
    L -.-> H[Hint panel]
    L -.-> K[Python code panel]
    ST --> SE[Settings]
    M --> SE
    SE --> PA[For parents]
    PA --> G[Grown-up check] --> X[Outside link]
```

Dotted lines are panels that open over the level.

| Screen | Purpose | Main contents |
|---|---|---|
| Start | Begin quickly | Play, Settings. First-time players go directly to level 1 |
| Station map | Choose a level | Corridor with 10 levels: done, current, locked; tidy badges |
| Level story | Set the scene | One or two sentences over the level, Start |
| Level | Solve the puzzle | Map, room dots, program, palette, Run, Step, Reset, Undo, Redo, Start over, Hint, Code |
| Predict level | Read code before running it | Map with tappable tiles, locked program, Check |
| Condition picker | Choose what an If checks | Available conditions in plain words |
| Hint panel | Help in three stages | Current hint, button for a bigger one, and later "Skip for now" |
| Python code panel | Connect blocks to real code | Same program as Python; the selected block is highlighted in both |
| Level complete | Celebrate and explain | What was learned, tidy badge, Next, Replay |
| World complete | Finish the adventure | Skills learned, a note that more worlds are planned, Station map |
| Settings | Adjust the app | Sound, speed, reduced motion, language, number style (Arabic only), erase progress |
| For parents | Build trust | What children learn, privacy statement, licences, contact |
| Grown-up check | Slow down children before outside links | One multiplication question, Cancel |

- **Phones:** portrait, with the map on top and the program below.
- **Tablets:** in landscape, map on the left and program on the right.
- **Back button:** closes an open panel first, then returns to the map. Work is saved automatically.
- **Grown-up check:** used before opening links outside the app. It is a simple barrier, not proof of age.
- **Story:** one or two short sentences at the start of a level, which can be dismissed.

### 6.1 Visual direction

The game looks like a **painted repair workshop**: bright, sturdy and clear, without looking babyish.

- **Workshop:** cobalt walls and a pale floor, so Bolt, machines and the dock stand out.
- **Workbench:** the program sits on a pale panel. Loops and decisions wrap around the blocks they control.
- **Meaning of colour:** marigold is Bolt and the main action, coral is broken or a mistake, mint is fixed. Each block group has its own colour, and always an icon and label too.
- **Restraint:** decoration stays in the workshop. Settings and parents' pages are plain white.
- **Motion:** only shows what the program is doing, such as moving, turning and repairing.

| Use | Colour |
|---|---|
| Cobalt, workshop | `#2348BD` |
| Floor | `#DCE6FB` |
| Marigold, Bolt and main action | `#FFB31F` |
| Ink, text and outlines | `#14204A` |
| Coral, broken and mistakes | `#EF5A43` |
| Mint, fixed and dock | `#2FC7A0` |
| Workbench | `#EDF2FC` |
| Blocks: move, act, repeat, decide | `#2D5BE3`, `#C93A22`, `#0B7A64`, `#7A3CC2` |

**Typefaces:** Red Hat Display for titles, Red Hat Text for the interface, and Adwaita Mono for Python. They are bundled in the app so it works offline. Confirm their licence files during M0. Section 6.2 lists the Arabic typefaces.

**Art:** Bolt, the machines and the icons in the drawings are original vector art, and can be the starting point for the final art.

### 6.2 Arabic, right to left

See the [Arabic screen designs](2026-12-22-robofix-screens-ar.html). They use the same colours, art and features.

| Mirrored | Never mirrored |
|---|---|
| Page layout and order of buttons | Workshop floor and all level maps |
| Back, next, undo, redo and outside-link icons | Turn left and turn right icons |
| Block nesting: edge on the right, handle on the left | Python code |
| Station map path: level 1 on the right | Run icon |
| Tablet layout: workshop on the right | Mathematics written with 0–9 |

- **Building it:** Flutter layouts use `start` and `end`, never `left` and `right`. Every screen is built and tested in both directions from M2.
- **Number grammar:** block labels use plural rules, not fixed text. Two is `كرّر مرتين`; three to nine is `كرّر 3 مرات`. The number chip can therefore show a word.
- **Number style:** 0–9 by default, matching Python. A setting switches the interface to ٠–٩. Python always keeps 0–9.
- **Switching language:** changes the text and direction immediately. Progress and unfinished programs are kept, because the program tree contains no translated text.
- **Python view:** each code line has its meaning in Arabic below it. These short explanations are part of each block's translated text and are hidden in English.
- **Tone:** commands to Bolt use the imperative, such as `تقدّم`. Text for the player avoids forms that address only boys or only girls.
- **Typefaces:** Droid Arabic Kufi for titles and main buttons, Noto Sans Arabic UI for everything else. No letter-spacing, and more line height than English.
- **Review:** an Arabic-speaking teacher or parent should check the wording, and children should test it in M6.

| English | Arabic |
|---|---|
| Move forward | تقدّم |
| Turn right / Turn left | استدر يمينًا / استدر يسارًا |
| Repair | أصلِح |
| Repeat … times | كرّر … مرات |
| If / Else | إذا / وإلا |
| On a broken machine | هنا آلة معطّلة |
| Path ahead is clear | الطريق أمامه سالك |
| Run / Step / Reset | تشغيل / خطوة / إعادة |
| Tidy code | برنامج مرتّب |

## 7. The first 10 levels

**World 1: The Repair Station.** Power has failed at a space station. Bolt must repair the machines and reach the charging dock.

**Map key:** `S` start, `.` floor, `#` wall, `B` broken machine, `D` dock.

**Goal in every level except 6:** repair every machine and *finish* on the dock.

| # | Title | New idea | Task | Max blocks | Tidy |
|---|---|---|---|---|---|
| 1 | Wake up, Bolt! | Commands run in order | Build | – | 2 |
| 2 | First repair | A different action | Build | – | 4 |
| 3 | Around the corner | Turning from Bolt's view | Build | – | 7 |
| 4 | Wrong turn | Finding a bug | Debug | – | 6 |
| 5 | Say it once | Repeat | Build | 3 | 2 |
| 6 | Where will Bolt stop? | Reading a loop | Predict | – | – |
| 7 | Mixed-up stairs | A pattern inside a loop | Reorder | 7 | – |
| 8 | Check first | If | Build | 6 | 4 |
| 9 | Find the way | If / else | Build | 6 | 4 |
| 10 | Restart the station | Combining everything | Build | 8 | 6 |

"Tidy" is the smallest number of blocks that solves the level. Levels 6 and 7 have no tidy badge because their blocks are fixed.

### Level 1: Wake up, Bolt!

Bolt faces east. Palette: Move.

```map
S.D
```

```python solution
robot.move()
robot.move()
```

Hints: (1) "Where does Bolt need to go?" (2) "Each Move goes one tile. Count the tiles." (3) Shows the first Move.

### Level 2: First repair

Bolt faces east. Palette: Move, Repair.

```map
S.BD
```

```python solution
robot.move()
robot.move()
robot.repair()
robot.move()
```

Hints: (1) "Bolt can only repair the machine it is standing on." (2) "Move to the machine first, then repair." (3) Shows Move, Move, Repair.

### Level 3: Around the corner

Bolt faces east. Palette: Move, Turn, Repair.

```map
S.#
#.#
#BD
```

```python solution
robot.move()
robot.turn_right()
robot.move()
robot.move()
robot.repair()
robot.turn_left()
robot.move()
```

Hints: (1) "Imagine you are Bolt. Which way are you facing?" (2) "Turning doesn't move Bolt. Turn first, then move." (3) Shows the first three blocks.

### Level 4: Wrong turn

Bolt faces north. The program is already there, but contains one bug. Palette: Move, Turn, Repair.

```map
#B.D
#.##
#S##
```

```python starter
robot.move()
robot.move()
robot.repair()
robot.turn_left()
robot.move()
robot.move()
```

```python solution
robot.move()
robot.move()
robot.repair()
robot.turn_right()
robot.move()
robot.move()
```

Hints: (1) "Use Step to watch one block at a time." (2) "The repair works. Look at what happens after it." (3) Highlights the Turn block.

### Level 5: Say it once

Bolt faces east. Palette: Move, Repeat. Six Move blocks do not fit in the limit of three.

```map
S.....D
```

```python solution
for step in range(6):
    robot.move()
```

Hints: (1) "You're doing the same thing many times. Is there a block for that?" (2) "Put one Move inside Repeat." (3) Shows Repeat with Move inside, but not the number.

### Level 6: Where will Bolt stop?

Bolt faces east. The program is locked, and the player taps the tile where Bolt will stop. The program then runs to show what really happens. The level is finished when all three rounds have been answered correctly. A round answered wrongly comes back after the others.

```map
.....
S....
.....
.....
```

Tiles are written as (column, row), counting from 0 at the top left.

Round A stops at (2, 3):

```python round 2,3
for step in range(2):
    robot.move()
    robot.move()
    robot.turn_right()
```

Round B stops at (0, 2):

```python round 0,2
for step in range(3):
    robot.move()
    robot.turn_right()
```

Round C stops at (3, 2). It shows that code after a loop runs only once:

```python round 3,2
for step in range(3):
    robot.move()
robot.turn_right()
robot.move()
```

Hints: (1) "Follow the code with your finger." (2) "Do everything inside Repeat, then start it again." (3) Shows where Bolt is after one repeat: (2, 1) facing south, (1, 1) facing south, and (1, 1) facing east.

### Level 7: Mixed-up stairs

Bolt faces east. All the blocks are given in the wrong order. The palette is empty.

```map
S.###
#B.##
##B.#
###BD
```

```python starter
for step in range(3):
    robot.turn_left()
    robot.repair()
    robot.move()
    robot.turn_right()
    robot.move()
robot.move()
```

```python solution
for step in range(3):
    robot.move()
    robot.turn_right()
    robot.move()
    robot.repair()
    robot.turn_left()
robot.move()
```

Any order that reaches the goal is accepted. Hints: (1) "Solve just one stair first." (2) "At the end of each repeat, Bolt should face the same way as at the start." (3) Puts the first two blocks in place.

### Level 8: Check first

Bolt faces east. The same program must work in both rooms. Palette: Move, Repair, Repeat, If. Condition: on a broken machine.

```map
SB.B..D
```

```map
S.B.BBD
```

```python solution
for step in range(6):
    robot.move()
    if robot.on_broken():
        robot.repair()
```

Hints: (1) "The broken machines are in different places. How can Bolt check?" (2) "After each Move, ask: is this machine broken?" (3) Shows Repeat with Move and an empty If.

### Level 9: Find the way

Bolt faces east. The corner is in a different place in each room. Palette: Move, Turn, Repeat, If/Else. Condition: path ahead is clear.

```map
S...
###.
###D
####
```

```map
S..#
##.#
##.#
##D#
```

```python solution
for step in range(6):
    if robot.path_ahead():
        robot.move()
    else:
        robot.turn_right()
```

Hints: (1) "What should Bolt do when the path is clear? And when it isn't?" (2) "Clear: move. Not clear: turn. Then repeat." (3) Shows the If/Else with Move in place.

### Level 10: Restart the station

Bolt faces east. The palette contains all six statement blocks. Both conditions are available, with only "ahead" offered for the path.

```map
S.B..
####B
####.
####D
```

```map
SB.##
##.##
DBB##
#####
```

```python solution
for step in range(8):
    if robot.path_ahead():
        robot.move()
    else:
        robot.turn_right()
    if robot.on_broken():
        robot.repair()
```

Hints: (1) "You solved both parts in levels 8 and 9." (2) "First find the way, then check for a broken machine. Repeat both." (3) Shows Repeat and the If/Else part.

### Hint and unlock rules

- The Hint button is always available. It glows after two failed runs, but never interrupts.
- Hints do not remove rewards.
- Finishing a level unlocks the next one.
- After all three hints and one more failed run, the hint panel offers "Skip for now". It unlocks the next level without marking this one as fixed.

## 8. Project structure

```text
ProgramingGames/
├── pubspec.yaml                 # Dart workspace: joins the packages below
├── docs/
├── app/
│   ├── lib/
│   │   ├── main.dart
│   │   ├── wiring/              # connects packages, registers block packs
│   │   ├── screens/
│   │   │   ├── start/
│   │   │   ├── level_map/
│   │   │   ├── level/           # level screen and RunController
│   │   │   ├── level_complete/
│   │   │   ├── settings/
│   │   │   └── parents/
│   │   ├── blocks/              # BlockAppearance: icons, colours, labels
│   │   ├── progress/            # ProgressRepository and local storage
│   │   ├── audio/
│   │   ├── theme/
│   │   └── l10n/                # translated text
│   ├── assets/
│   │   ├── levels/world_1/      # level JSON
│   │   ├── levels/text/         # en.json and ar.json
│   │   └── images/ audio/ fonts/
│   ├── test/
│   └── integration_test/
└── packages/
    ├── program_model/           # pure Dart
    │   └── lib/src/{tree,specs,editing,validation,code_view,json}/
    ├── execution_engine/        # pure Dart
    │   └── lib/src/{frames,events,values,world_port}/
    ├── block_packs/             # pure Dart
    │   └── lib/src/{core,robot}/
    ├── robot_world/             # pure Dart
    ├── level_kit/               # pure Dart
    │   └── lib/src/{format,goals,tasks,hints}/
    ├── block_editor/            # Flutter
    │   └── lib/src/{controller,program_view,palette,drag,code_panel}/
    └── game_scene/              # Flutter and Flame
```

**Outside packages in the MVP:** `flame`, `shared_preferences`, an audio package, `url_launcher`, and `material_ui`, Flutter's own package for Material widgets. State uses Flutter's built-in `ChangeNotifier`, so no package forces a state-management library on the others. Each new dependency must be checked against Google Play's Families policy.

## 9. Error handling

| Problem | What happens |
|---|---|
| Saved data is damaged | Keep a copy, start with fresh progress and tell the player simply |
| Saved data is from an older version | Upgrade it step by step |
| A saved program uses an unknown block, or its blocks are damaged | Discard that unfinished program only and load the level's starter |
| A level file is invalid | Tests block the release. In the app, show "This level can't open" and return to the map |
| The app closes during a run | The program is already saved. The level opens in editing state |
| A block's code crashes | Stop the run, show a general message, keep the program |

There is no automatic crash reporting in the MVP because the app has no internet access. Google Play's own Android statistics may still show crashes from users who share them.

## 10. Testing

| Test | What it proves |
|---|---|
| Model tests | Editing, undo, validation and saving work; a block cannot move into itself |
| Engine tests | Correct order, loops, conditions, failures and step limit |
| Room tests | Rooms run in order, start fresh, and stop at the first failure |
| Block pack test | Every block has all four parts, including translated labels |
| Code view tests | Blocks produce exactly the expected Python |
| Language tests | Every text exists in each language; number grammar is correct from 2 to 9 |
| Level tests | Every solution passes in every room; every starter fails; no shorter program beats the tidy number; solutions respect the palette and limits |
| Editor widget tests | Tap, drag, reorder, delete and nesting work, in both reading directions |
| Full-app test | A player can finish levels 1 and 5 with real touches |
| Architecture check | No package imports something it has not declared |
| Offline check | The release build has no internet permission |
| Real-device check | Dragging is smooth on a low-cost phone |
| Children's playtest | The game is understandable and fun |

## 11. MVP scope

| Included | Not included |
|---|---|
| Explorer mode with 8 block types | Coder mode and typed Python |
| World 1 with 10 levels and 4 task types | Variables, functions and `while` levels |
| Drag, tap, reorder, undo and redo | Level maker and sharing |
| Run, Step, Reset, highlighting, speed | Accounts, cloud saving and online features |
| Three-stage hints | AI helper |
| Read-only Python view | Voice narration |
| Local progress, settings and parents page | Ads, purchases and analytics |
| Arabic and English, with both number styles | Other languages |
| Android phones and tablets | iPhone and website |

**Ages:** the MVP mainly serves ages 8–11 and older beginners. Experienced players aged 12–15 will probably find it short and easy. Coder mode is the release aimed at them.

## 12. Milestones

Each milestone ends with something you can check before the next one starts.

| # | Milestone | Finished when |
|---|---|---|
| M0 | **Setup and drag test.** Install tools, create the workspace, build a throwaway drag prototype | The level 10 program, our deepest one, can be built comfortably on a real low-cost phone. Otherwise we change the interaction design |
| M1 | **Brain.** Model, engine, blocks, robot rules and level format, without a UI | All 10 levels pass automatic tests |
| M2 | **Editor.** Palette, drag, tap, reorder, undo and code panel | Every level's solution can be built by touch, in both reading directions |
| M3 | **Playable level.** Flame scene, Run, Step, Reset and highlighting | Levels 1–5 can be played from start to finish in Arabic and English |
| M4 | **Complete game.** All levels, task types, hints, map, progress, settings, parents page, and all text in both languages | A new player can go from Start to level 10 offline in either language, and an Arabic speaker has checked the wording |
| M5 | **Quality.** Final art, sound, accessibility, tablets, and the extension test | `while` is added by changing only `block_packs`, block appearance and text |
| M6 | **Children's playtest.** 5–8 children, some playing in Arabic and some in English, with parents' permission | The biggest problems are fixed and tested again |
| M7 | **Store release.** Privacy policy and store page in both languages, closed test | Google grants production access |

New personal Google Play accounts must run a closed test with [at least 12 testers for 14 days in a row](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en). Start finding testers during M4.

**After the MVP:** World 2 (`while`, variables), then Coder mode, World 3 (functions), and iPhone.

## 13. Main risks

| Risk | Response |
|---|---|
| Dragging nested blocks feels bad on small phones | Test first (M0). Tapping can do everything dragging can |
| Level 9 or 10 is too big a jump | Watch closely in M6. Add practice levels, which need no code |
| Older players find it childish | Robot and space style, no baby talk, Coder mode next |
| Too much architecture before the game is fun | Seven small packages, only eight blocks, playable in M3 |
| Arabic wording is unclear or unnatural for children | An Arabic-speaking teacher or parent checks it in M4, then children test it in M6 |
| Art and sound take longer than code | Start from the vector art in the screen designs. Choose sound sources and licences during M3 |

## 14. Changes made while planning

These fill gaps. They do not change what was approved.

| Gap | Decision |
|---|---|
| No way to change a Turn block's direction | Tap its arrow. New Turn blocks start as right |
| Nesting limit was not defined exactly | Three levels; blocks that hold others only at levels 1 and 2 |
| Several failure messages could apply | Fixed order in section 5.4 |
| Level 6's third hint was the same for every round | Each round has its own position |
| Hint text was named in two different ways | Found by position in the text file |
| `IconData` cannot show our own icons | Icons are drawn from the approved art in `docs/content/art/` |
| Flutter's translations are functions, not keys looked up by name | `BlockAppearance` holds label functions instead of `labelKey` |
| The scene plays engine events | `game_scene` may also depend on `execution_engine` |
| Flutter 3.50 moved its Material widgets into a separate package | The app uses `material_ui`; the old import is deprecated |
| The hint button's glow after a hint was opened was not defined | It glows again after two more failed runs, until all three hints are open |
| An empty block followed by another block's check looked like one step | Each is a step of its own |
| Python explanations in Arabic had no text | Added to `docs/content/app_ar.arb` |
