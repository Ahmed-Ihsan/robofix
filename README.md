# RoboFix

An offline Android puzzle game that teaches programming to ages 8–15, in Arabic and English. Start with [notes.md](notes.md) for the current state and the next step.

## Set up

1. Flutter 3.50.4 is expected in `~/development/flutter`. Add it to your path:

   ```bash
   export PATH="$HOME/development/flutter/bin:$PATH"
   ```

2. Get the packages from the project folder:

   ```bash
   flutter pub get
   ```

3. For Android, install Android Studio with the latest SDK Platform, Build-Tools, Command-line Tools and Platform-Tools, and a Java compiler (`sudo dnf install java-25-openjdk-devel`). Then read and accept the licences:

   ```bash
   flutter doctor --android-licenses
   ```

## Check everything

```bash
tool/check.sh
```

This checks formatting, analyses all code and runs every test. The level 10 search takes about a minute. To skip it, run `dart test -x slow` inside `packages/level_kit`.

## Structure

| Folder | Responsibility | Depends on |
|---|---|---|
| `packages/program_model` | The player's program as data, editing, undo, validation, code view | nothing |
| `packages/execution_engine` | Runs a program step by step | `program_model` |
| `packages/robot_world` | The robot's grid and rules | `execution_engine` |
| `packages/block_packs` | The eight blocks: contents, behaviour and Python | the three above |
| `packages/level_kit` | Level files, goals, hints, playing through all rooms | model, engine, world |
| `packages/block_editor` | The block editor (M2) | Flutter, `program_model` |
| `packages/game_scene` | The drawn robot and room (M3) | Flutter, Flame, world, engine |
| `app` | Screens, texts, saving, sound | all of the above |

The first five are plain Dart and never import Flutter. The analyser reports an error when a package uses another one that is not in its `pubspec.yaml`.

**To add a block:** add its specification, behaviour and Python to a pack in `block_packs`. The model, engine and editor do not change.

**To add a level:** add a file to `app/assets/levels/world_1` and its texts to `app/assets/levels/text`. The tests prove that it can be solved.
