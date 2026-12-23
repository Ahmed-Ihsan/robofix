# RoboFix: project notes

Last updated: 2026-12-23

## The idea

An offline Android puzzle game that teaches programming to ages 8–15. Players repair a space station by programming a robot called Bolt (بولت). They start with drag-and-drop blocks and move toward real Python.

"RoboFix" / «روبوفيكس» is a working title. Nobody has checked yet whether the name is free.

## Start here in a new chat

Send this message:

> Read notes.md. The first world of RoboFix is complete and can be played by tapping. Help me with the next step.

**Next step:** you play the whole game on the emulator in both languages, test dragging on a real phone, and give the Arabic review sheet ([docs/content/arabic-review.md](docs/content/arabic-review.md)) to an Arabic-speaking teacher or parent. M4 is built (2026-12-23). M5 needs detailed steps and your approval first. Dragging in the editor (Task 17) must not start before the drag test passes on a real phone (see below). The steps are in the [implementation plan](docs/superpowers/plans/2026-12-22-robofix-implementation.md).

## Where we are

- [x] Specification and screen designs in English and Arabic, approved
- [x] Implementation plan, 42 tasks. You approved **Part A only** (Tasks 1–12)
- [x] M1: the game's "brain" is built and tested, without screens
- [x] M0, Claude's part: Flutter 3.50.4 is installed in `~/development/flutter`, the app project exists, and the drag test app is ready
- [x] Android tools installed (Claude, 2026-12-23): JDK 17, Android SDK 36, and the Android emulator. `flutter doctor` passes for Android
- [x] First Android build: `app-debug.apk` built and run on the emulator (debug only; release signing is still open)
- [ ] **You:** run the drag test on a real phone with 3–4 GB of memory. The emulator run is not a substitute
- [x] M2, Tasks 13–16: texts, fonts, art, block drawing and tapping are built and reviewed (2026-12-23)
- [x] M2, Task 18: the Python panel is built (2026-12-23)
- [x] M3, Tasks 19–22: levels 1–5 can be played from start to finish in both languages (2026-12-23), and levels 7–10 open too. Built without the Flame game engine
- [x] M4, Tasks 23–30 and Task 31 Step 1: the complete game in both languages, built and reviewed (2026-12-23). Waiting for you: the Arabic review and the two addresses for the parents' page
- [x] The project is public on GitHub: https://github.com/Ahmed-Ihsan/robofix (2026-12-23, branch `main`). It has no licence yet
- [ ] Dragging (Task 17), after the drag test passes on a real phone
- [ ] M5 onwards: needs detailed steps and your approval first

## What is built

| Part | What it does |
|---|---|
| `packages/program_model` | The player's program: add, move, copy, delete, undo, checks, Python view |
| `packages/execution_engine` | Runs a program step by step and stops endless loops |
| `packages/robot_world` | Bolt, the rooms and the rules |
| `packages/block_packs` | The eight blocks |
| `packages/level_kit` | Reads levels, plays all rooms, chooses messages, hints and predict rounds |
| `packages/block_editor` | Shows and edits the program by tapping, and shows it as Python |
| `packages/game_scene` | Draws and moves Bolt and the room |
| `app` | Start, station map, levels, the predict level, hints, stories, completed pages, settings, the parents' page, and saving |
| `app/assets/levels` | The ten levels and their texts in both languages |
| `prototypes/drag_test` | A small throwaway app for the drag test |

Not there yet: sound and music, dragging, and the links to a privacy policy and a contact address (hidden until you give them).

[README.md](README.md) explains how to set up, check everything, and add blocks or levels.

## The drag test

1. Install Android Studio. In its SDK Manager, install the latest SDK Platform, Build-Tools, Command-line Tools and Platform-Tools.
2. Install the Java compiler:

   ```bash
   sudo dnf install java-25-openjdk-devel
   ```

3. Read and accept the Android licences yourself:

   ```bash
   ~/development/flutter/bin/flutter doctor --android-licenses
   ```

4. Connect a low-cost Android phone (3–4 GB of memory) with USB debugging on, then run:

   ```bash
   cd ~/Documents/myProject/ProgramingGames/prototypes/drag_test && ~/development/flutter/bin/flutter run --profile
   ```

   The first run downloads more files, so it can take a long time.

5. Build the level 10 program three times by dragging, in Arabic and in English:

   ```python
   for step in range(8):
       if robot.path_ahead():
           robot.move()
       else:
           robot.turn_right()
       if robot.on_broken():
           robot.repair()
   ```

Swipe the row of blocks sideways to find "If/else". Tap a white label to change a number or a question. Press Clear before each attempt. The app shows your time and extra moves in one list for both languages, so write down which language each result was. The test **passes** when:

- [ ] The third attempt in each language takes less than 90 seconds
- [ ] The third attempt in each language shows +2 or less. The number after + counts extra moves
- [ ] Dragging has no visible stutter, and fewer than 5% of frames are slower than 16 ms. Press `P` in the terminal to show the speed graph on the phone
- [ ] All words are readable in both languages
- [ ] One other person, ideally a child aged 8–11, puts a block inside Repeat without help

Tell Claude the results. If it passes, Claude records the decision in `docs/decisions/0001-drag-interaction.md`, deletes the prototype and prepares M2. If it fails, change section 5.2 of the specification together first.

## Files

| File | What it contains |
|---|---|
| [Specification](docs/superpowers/specs/2026-12-22-robofix-design.md) | Architecture, blocks, levels, project structure, scope and milestones |
| [Implementation plan](docs/superpowers/plans/2026-12-22-robofix-implementation.md) | 42 tasks in order. Part A is done; Part B needs more detail before each milestone |
| [English screens](docs/superpowers/specs/2026-12-22-robofix-screens.html) | 20 screens, a playable example and the visual system |
| [Arabic screens](docs/superpowers/specs/2026-12-22-robofix-screens-ar.html) | The same 20 screens, right to left, with the direction rules |
| `docs/content/` | Interface texts in both languages, the artwork, and the design checks |

If these notes and the specification disagree, the specification is correct.

## Decisions you made

| Topic | Decision |
|---|---|
| Purpose | A public product |
| Ages | 8 to 15 |
| Platform | Mobile app first |
| Technology | Flutter |
| Block editor | Our own lightweight editor, not Blockly |
| Editing | Drag-and-drop, tap to add, and reorder |
| Architecture | Modular. The program model, engine, editor and game are separate |
| Internet | Offline-first, no backend |
| Languages | **Arabic and English, both in the first release** |

## Choices I suggested

These are in the specification. You can still change any of them.

- Android first, iPhone later.
- The first version has blocks and a read-only Python view. Coder mode comes in a later release, so the first version mainly suits ages 8–11 and older beginners.
- No accounts, ads, tracking, coins or leaderboards.
- Progress stays on the device, so it is lost when changing phones.
- The app follows the phone's language, and players can switch in Settings.
- Numbers show as 0–9 by default to match Python. Arabic players can switch to ٠–٩.

## First version

- 10 levels: steps in order, finding bugs, loops, if, and if/else
- 8 block types
- Run, Step, Reset, undo and three-stage hints
- Python view, with each line explained in Arabic
- Arabic and English, on phones and tablets

**Later:** World 2 (`while`, variables), Coder mode, World 3 (functions), iPhone.

## Milestones

| # | Goal |
|---|---|
| M0 | Set up the tools and test dragging on a real low-cost phone |
| M1 | Model, engine, blocks and levels, without screens |
| M2 | Block editor, in both reading directions |
| M3 | Levels 1–5 playable |
| M4 | Complete game in both languages |
| M5 | Final art, sound, accessibility and tablets |
| M6 | Test with 5–8 children |
| M7 | Release on Google Play |

## To do outside the code

- [x] Install the Android tools and accept the licences. Done without Android Studio: command-line SDK in `~/Android/Sdk`, JDK 17 in `~/development/jdk17`
- [ ] Get a low-cost Android phone for the M0 drag test
- [ ] Check that the name is free in both languages
- [ ] Ask an Arabic-speaking teacher or parent to check the Arabic wording
- [x] Write the remaining level stories and hints in Arabic (still need a review)
- [ ] Choose sounds and music, and check their licences
- [x] Check the licences of the five typefaces: open licences (OFL and Apache 2.0). Their licence texts must be included in the app
- [ ] Confirm the permanent app id before the first upload. The plan uses `app.robofix.game`
- [ ] Find at least 12 people for the Google Play test. It must run for 14 days in a row, so aim for 15 or more
- [ ] Find 5–8 children for the playtest, with their parents' permission
- [ ] Write a privacy policy in both languages
- [ ] Get legal advice before adding accounts, sharing or payments for children

## Main risks

1. Dragging nested blocks may feel difficult on small phones. We test this first, and tapping can do everything dragging can.
2. Levels 9 and 10 may be too big a jump. We watch this in the playtest and can add practice levels without code.
3. Players aged 12–15 may find the first version too easy until Coder mode arrives.

## Technical decisions made while building

- Flutter moved its buttons and other Material widgets into its own package, `material_ui`. The app uses it, so it needs one more package than the plan first listed.
- The Android build tool is set to version 9.3.2, because 9.3.1 can crash in the release checks. The first real build used JDK 17 (Temurin), because Java 25 needs a `javac` that was not installed; Java 25 has still not been tried for a build.
- The code is on the Git branch `m0-m1-foundation`. Nothing is merged into `main` or uploaded. Keep it there until the drag test and the first Android build pass.
- `.superpowers/sdd/2026-12-22-robofix-implementation/progress.md` is Claude's work log for this plan. A new chat continues from it. It is not in Git, so do not delete it.
- For the real editor (M2): when a drag starts on top of a drop area, Flutter calls the area's `onMove` before the block's `onDragStarted`. Read the dragged block from the drag details, and test moving placed blocks, not only new ones.
- You approved drawing the workshop without Flame on 2026-12-23. Flame kept drawing even when nothing moved, which uses battery. Flutter's own drawing stops.
- Progress is saved on the phone at most 500 ms after a change, and at once when the app is hidden. Damaged saved data is copied aside, and the game starts fresh with a message.
- Solving a level removes its unfinished program. Skipping keeps it, so the player can come back (changed after the M4 review; the plan first said both remove it).
- A new player who taps Play goes straight to level 1, with the map below it. Everybody else goes to the map.
- The settings have no sound rows yet; they come with sound. The sheets with choices also have Cancel.
- The links on the parents' page stay hidden until you give the addresses (`app/lib/wiring/outside_links.dart`). Each link asks a sum first and opens in the phone's own browser or mail app.
- The release app has no internet permission (checked with `aapt2` on 2026-12-23).
- The Arabic review sheet is made by `app/tool/arabic_review.dart`. A test fails when it is out of date.
- The message about a finished room stays for 1.5 seconds at every speed, so it can be read. Someone who steps does not wait for it.
- After Reset, a block with a problem stays marked until the next edit or run.
- For 400 ms after Run or Reset, the run bar ignores Run, Reset, Undo and Redo, so a double tap cannot stop a run or change the program.
- The level's header shows only its number, as in the pictures. A screen reader also hears the title.
- A turned phone has two columns. In a very short window, everything above the run bar scrolls.
- In the editor, a tap anywhere on a block selects it, not only on its top row. A second tap, or a tap on the empty bench, deselects it.
- The block tools (move, copy, delete, turn) are in a fixed row above the palette. You chose this on 2026-12-23. Below the block, as first designed, the tools moved away under the finger. The screen pictures in the specification still show the old place.
- The Python panel takes the place of the tools and the palette, so it never covers the program. Its lines are 48 dp high, more than in the pictures, because children tap them.
- With very large text, the words under the palette tiles shrink to fit on one line, so a word is never cut.
- The hint button glows after two failed runs, and again after two more, until all three hints are open.
- The level reader refuses any level that cannot work, for example one without a solution.
- A damaged saved program is refused before it runs. Later, only that unfinished program is discarded.
- The full search for level 10 tries about a million programs. It makes them one at a time, because keeping them all in memory used 23 GB and crashed the computer's apps.

## Small things left for later

- From the M4 review, all small:
  - The "progress could not be read" message stays on Start after Erase, until Play is tapped.
  - If the phone's storage cannot be read twice in a row, the game starts fresh, and the first save writes over the real progress (a copy is kept until Erase).
  - If a save fails just before Erase and the app is then killed, the old progress can come back.
  - The hidden station map rebuilds on every edit in a level.
  - The grown-up check does not read Persian digits (۰–۹).
  - A level file that is missing (not damaged) makes its tap do nothing.
  - Map places use `left` positions, computed for both directions by hand.
  - After a wrong answer in the grown-up check, a quick second tap on Continue changes the question again.
- Add a test for a world that crashes while doing a command.
- Add a test for editing a program that is already over its block limit.
- From the editor review (Tasks 13–16), all small:
  - An open picker keeps its old title if the phone's language changes.
  - On wide screens the palette tiles do not fill the width. Do this with the tablet work.
  - The pickers show the current value by colour only, or not at all. Fix before the accessibility check in M5.
  - A screen reader says only "3, button" for the number of a loop. Fix before the accessibility check in M5.
  - Choosing the condition that is already there adds an empty undo step.
  - A double tap on a number opens and closes its picker.
  - A very fast run can leave the running block about 11 dp out of view.
  - Add tests for: scrolling without animations, the spoken "selected", deleting a block while its condition picker is open, and redo while locked.

## Checks done so far

- `tool/check.sh` passes: formatting, analysis and all tests of the seven packages and the app.
- The drag test app's seven tests build a program by dragging, move a placed block by its handle and by a long press (all in Arabic and in English), and check scrolling during a drag. They pass (`flutter test`, 2026-12-23).
- Drag test on the Android emulator (`robofix_test`, Pixel 6 profile, Android 36, x86_64): `flutter run --profile` starts and shows the Arabic and English layout with all six blocks. Trying it by hand found a bug: moving a block that was already placed failed and left a copy stuck on the screen. It is fixed, and you confirmed that dragging works on the emulator. No times or extra moves were recorded.
- The first debug APK of the game (`app/`), before M2: built with `flutter build apk --debug`, installed and launched on the same emulator.
- Block editor and Python panel (Tasks 13–16 and 18, 2026-12-23): with taps only, the tests solve levels 1–5 and 7–10 in both reading directions. Level 10 was also built with real taps on the emulator, in English and in Arabic.
- An independent review of the editor found no critical problems. Its three important findings, one small finding that Claude rated higher (palette words ran together in large text), and one bug found while fixing are all fixed, with tests that failed first. The fixes were not reviewed again.
- Python panel: on the emulator, every line of level 10 except the first was tapped and marked the right block, in English and in Arabic (in Arabic the first `if` was not recorded).
- Playable levels (Tasks 19–22, 2026-12-23): tests play levels 1–5 one after the other in both languages, and levels 8–10 in English, through the whole app with taps. On the emulator, an automatic test plays levels 1 and 5 in both languages. Level 4 was also failed, fixed and solved there in Arabic with taps sent to the emulator, and leaving the app during a run and turning the phone were checked.
- An independent review of Tasks 18–22 found no critical problems, 5 important and 6 small ones. All are fixed, each code fix with a test that failed first. The fixes were not reviewed again.
- The complete game (Tasks 23–31, 2026-12-23): tests play all ten levels one after the other from Start, in both languages. On the emulator, an automatic test plays levels 1 and 2 from Start in both languages, also in airplane mode. The release app was tried by hand in airplane mode: settings in Arabic, Arabic digits, the parents' page, the licences, Erase, and back to level 1.
- An independent review of Tasks 23–30 found no critical problems, one important one (skipping threw away the unfinished program) and eight small ones. The important one is fixed with tests that failed first. The fix was not reviewed again.
- Not done yet: trying the editor, the Python panel and the levels by hand (plan Task 16, Step 10; Task 18, Step 13; Task 22, Step 12), and listening with a real screen reader (TalkBack).
- To run the emulator test: `cd app && flutter test integration_test -d emulator-5554`.
- Not done yet: the drag test by hand on a real phone (see the outside-the-code list). This is still the gate before Task 17.
- Every level's solution works in every room, in the real game engine.
- No shorter solution exists for the levels with a "Tidy code" badge.
- Levels 8 and 9 cannot be solved without a condition.
- An independent review found no critical problems. Its important findings are fixed and tested, but the fixes were not reviewed again.
- The research was mostly read as search summaries, and most of the studies tested teenagers or adults. Testing with real children matters more.
