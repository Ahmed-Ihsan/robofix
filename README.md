<div align="center">

# 🤖 RoboFix

**Fix the station. Learn to code.**
**نصلح المحطة ونتعلّم البرمجة**

An offline puzzle game for Android that teaches programming to children aged 8–15, in **Arabic** and **English**.

[![Flutter](https://img.shields.io/badge/Flutter-3.50-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.14-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Platform](https://img.shields.io/badge/platform-Android-3DDC84?logo=android&logoColor=white)](#getting-started)
[![Languages](https://img.shields.io/badge/languages-العربية%20%7C%20English-2348BD)](#arabic-first-not-translated-later)
[![Offline](https://img.shields.io/badge/internet-not%20needed-2FC7A0)](#privacy-by-design)
[![Status](https://img.shields.io/badge/status-in%20development-FFB31F)](#roadmap)

<img src="docs/images/screens_en.png" alt="RoboFix in English: start screen, station map, a level, a hint and the level complete screen" width="100%">

</div>

---

## The idea

The power is out at the repair station, and Bolt the robot needs help. The player builds short programs from blocks (**move**, **turn**, **repair**, **repeat**, **if / else**), runs them, and watches Bolt follow them step by step. When Bolt bumps into a wall or misses a broken machine, the game says what went wrong, in words a child understands, and the player fixes the program.

Every level teaches one idea. By the end of the first world, players can put steps in order, find bugs, use loops, and make decisions with conditions. They can also open any program **as real Python**, so the blocks lead to text code they will meet later.

## Highlights

| | |
|---|---|
| 🧩 **Blocks that fit a small phone** | Tap to add, move, copy and delete. Every action works with taps, so no drag is ever needed. Large touch targets (≥ 48 dp), and the layout still works at 200 % system text. |
| ▶️ **Run, step, reset** | Watch the program run, or go one block at a time. The block that is running is marked, and so is the block that caused a problem. |
| 🐍 **See it as Python** | Any program can be shown as Python. Tapping a line marks its block. |
| 🔮 **"Where will Bolt stop?"** | A predict level: read a program and tap the tile where Bolt will stop, before it runs. |
| 💡 **Hints, one step at a time** | Three hints per level, from a nudge to a partial example. The hint button lights up after two failed runs. |
| ⭐ **Tidy code** | A star for solutions that use the fewest blocks, so players think about loops instead of copying blocks. |
| 🗺️ **Station map** | The corridor lights up as levels are fixed. A level can be skipped and solved later. |
| 💾 **Progress kept on the phone** | Unfinished programs are saved within a second, and also when the app is closed. Damaged saved data never stops the game. |

## Arabic first, not translated later

<img src="docs/images/screens_ar.png" alt="RoboFix in Arabic: the same screens, mirrored from right to left" width="100%">

Arabic is designed in from the start, not added afterwards:

- The whole interface is mirrored from right to left, including the station map and the block editor.
- Children can choose Western (0–9) or Arabic-Indic (٠–٩) digits. Python code always keeps 0–9, as real code does.
- The level stories, hints and messages were written for children in both languages.
- Typefaces chosen for both scripts: Red Hat Display and Text, Droid Arabic Kufi and Noto Sans Arabic UI.

## More screens

<img src="docs/images/screens_more.png" alt="A predict level, the Python view, a failed run in Arabic, the settings in Arabic, and the grown-up check" width="100%">

## Privacy by design

RoboFix is made for children, so it collects nothing:

- **No internet permission** in the release app (checked with `aapt2 dump permissions` on every release build).
- No accounts, no ads, no analytics and no tracking.
- Progress stays on the device. Erasing it in the settings removes it.
- Links that leave the app (privacy policy, contact) are behind a grown-up check and open in the phone's own browser.

## Architecture

The game is a [Dart workspace](https://dart.dev/tools/pub/workspaces) of small packages. The game's logic is plain Dart and never imports Flutter, so it is fast to test and easy to reuse.

```mermaid
flowchart BT
    model["program_model<br/><sub>programs, editing, undo, checks, Python</sub>"]
    engine["execution_engine<br/><sub>runs a program step by step</sub>"]
    world["robot_world<br/><sub>Bolt, rooms and rules</sub>"]
    packs["block_packs<br/><sub>the eight blocks</sub>"]
    levels["level_kit<br/><sub>levels, goals, hints, predict rounds</sub>"]
    editor["block_editor<br/><sub>Flutter block editor</sub>"]
    scene["game_scene<br/><sub>Flutter drawing of the workshop</sub>"]
    app["app<br/><sub>screens, texts, saving</sub>"]

    engine --> model
    world --> engine
    packs --> world
    levels --> packs
    editor --> model
    scene --> world
    app --> levels
    app --> editor
    app --> scene
```

| Package | Responsibility | Uses Flutter |
|---|---|:---:|
| [`program_model`](packages/program_model) | The player's program as data: editing, undo, validation, Python view | – |
| [`execution_engine`](packages/execution_engine) | Runs a program step by step and stops endless loops | – |
| [`robot_world`](packages/robot_world) | The robot's grid and its rules | – |
| [`block_packs`](packages/block_packs) | The eight blocks: contents, behaviour and Python | – |
| [`level_kit`](packages/level_kit) | Reads level files, checks goals in every room, chooses messages and hints | – |
| [`block_editor`](packages/block_editor) | Shows and edits a program by tapping, and shows it as Python | ✓ |
| [`game_scene`](packages/game_scene) | Draws Bolt and the room, and moves Bolt | ✓ |
| [`app`](app) | Screens, texts, navigation and saving | ✓ |

The analyser reports an error when a package uses another one that is not in its `pubspec.yaml`, so these boundaries cannot drift.

**Adding a block:** add its specification, behaviour and Python to a pack in `block_packs`. The model, engine and editor do not change.

**Adding a level:** add a file to `app/assets/levels/world_1` and its texts to `app/assets/levels/text`. The tests prove that every level can be solved in every room, and that no shorter solution exists for levels with a tidy-code star.

## Quality

- **500+ automated tests** across the packages and the app: unit tests, widget tests, golden pictures of every screen in both languages, and tests that play the whole game with real taps.
- Integration tests run on an Android emulator, including in airplane mode.
- Every screen is checked at 320 × 640 with 200 % text, in landscape, and from right to left.
- Fast double taps on any button do exactly one thing.

## Getting started

1. Install [Flutter](https://docs.flutter.dev/get-started/install) **3.50.4** and add it to your path:

   ```bash
   export PATH="$HOME/development/flutter/bin:$PATH"
   ```

2. Get the packages from the project folder:

   ```bash
   flutter pub get
   ```

3. For Android, install the Android SDK (Platform, Build-Tools, Command-line Tools and Platform-Tools) and JDK 17, then accept the licences:

   ```bash
   flutter doctor --android-licenses
   ```

4. Run the game on a phone or an emulator:

   ```bash
   cd app && flutter run
   ```

### Check everything

```bash
tool/check.sh
```

This checks the formatting, analyses all code and runs every test of every package at the same time. The search that proves level 10 has no shorter solution takes about a minute. To skip it, run `dart test -x slow` inside `packages/level_kit`.

To run the tests on a connected emulator:

```bash
cd app && flutter test integration_test -d emulator-5554
```

## Roadmap

- [x] The game's logic: programs, engine, robot world, blocks and levels
- [x] Block editor by tapping, and the Python view
- [x] Ten playable levels in both languages
- [x] Complete game: saving, stories, hints, predict level, station map, settings, parents' page
- [ ] Dragging blocks, after a drag test on a low-cost phone
- [ ] Sound and music
- [ ] Review of the Arabic wording by a teacher ([review sheet](docs/content/arabic-review.md))
- [ ] Playtest with children, then a closed test on Google Play

## Documentation

- [Design specification](docs/superpowers/specs/2026-12-22-robofix-design.md)
- [Implementation plan](docs/superpowers/plans/2026-12-22-robofix-implementation.md)
- [Project notes and current state](notes.md)

---

<div align="center">

Made with Flutter, for children who are curious about how things work.

</div>
