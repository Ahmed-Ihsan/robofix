#!/usr/bin/env bash
# Formats, analyses and tests every package. Run it before each commit.
set -euo pipefail
cd "$(dirname "$0")/.."

dart format --output=none --set-exit-if-changed app packages
flutter analyze

logs=$(mktemp -d)
trap 'rm -rf "$logs"' EXIT
names=()
jobs=()

# start <name> <folder> <test command...>: runs one package's tests in the background
start() {
  local name=$1 folder=$2
  shift 2
  (cd "$folder" && "$@") >"$logs/$name" 2>&1 &
  names+=("$name")
  jobs+=($!)
}

for name in program_model execution_engine robot_world block_packs level_kit; do
  start "$name" "packages/$name" dart test --reporter=failures-only
done
for folder in packages/block_editor packages/game_scene app; do
  if [ -d "$folder/test" ]; then start "$(basename "$folder")" "$folder" flutter test; fi
done

failed=0
for i in "${!names[@]}"; do
  if wait "${jobs[$i]}"; then echo "passed  ${names[$i]}"; else
    failed=1
    echo "FAILED  ${names[$i]}"
    cat "$logs/${names[$i]}"
  fi
done
[ "$failed" -eq 0 ] && echo "All checks passed."
exit "$failed"
