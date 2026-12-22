# RoboFix: project notes

Last updated: 2026-12-22

## The idea

An offline Android puzzle game that teaches programming to ages 8–15. Players repair a space station by programming a robot called Bolt (بولت). They start with drag-and-drop blocks and move toward real Python.

"RoboFix" / «روبوفيكس» is a working title. Nobody has checked yet whether the name is free.

## Where we are

- [x] Research features and similar games
- [x] Choose the technology and approach
- [x] Write the specification
- [x] Design the screens in English and Arabic
- [x] Approve the specification and designs (2026-12-22)
- [x] Write the implementation plan
- [ ] **Approve the plan (next step)**
- [ ] Start building

No app code has been written.

## Files

| File | What it contains |
|---|---|
| [Specification](docs/superpowers/specs/2026-12-22-robofix-design.md) | Architecture, blocks, levels, project structure, scope and milestones |
| [Implementation plan](docs/superpowers/plans/2026-12-22-robofix-implementation.md) | 42 tasks in order. M0 and M1 are ready to build |
| [English screens](docs/superpowers/specs/2026-12-22-robofix-screens.html) | 20 screens, a playable example and the visual system |
| [Arabic screens](docs/superpowers/specs/2026-12-22-robofix-screens-ar.html) | The same 20 screens, right to left, with the direction rules |
| `docs/content/` | Final texts in both languages, the ten level files, the artwork, and the checks |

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

- [ ] Install Android Studio and accept its licences (plan, Task 1). Flutter is not installed yet either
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

## Checks done so far

- Every level solution works in every room, tested in a small simulator and not in a real app.
- No shorter solution exists for the levels with a "Tidy code" badge.
- The research was mostly read as search summaries, and most of the studies tested teenagers or adults. Testing with real children matters more.
