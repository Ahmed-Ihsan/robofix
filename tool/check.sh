#!/usr/bin/env bash
# Formats, analyses and tests every package. Run it before each commit.
set -euo pipefail
cd "$(dirname "$0")/.."

dart format --output=none --set-exit-if-changed app/lib packages
flutter analyze

for package in program_model execution_engine robot_world block_packs level_kit; do
  echo "== $package"
  (cd "packages/$package" && dart test --reporter=failures-only)
done

for package in packages/block_editor packages/game_scene app; do
  if [ -d "$package/test" ]; then
    echo "== $package"
    (cd "$package" && flutter test)
  fi
done
echo "All checks passed."
