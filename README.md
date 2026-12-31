# Compile Errors: The Slant Yard

Book 16 of Compile Errors: Volume II. A calm diagonal brace logic puzzle (Slant / Gokigen Naname) for iPhone and iPad, built with Godot 4.8.

Current stage: M3 complete. Playable portrait UI, save/load, UI smoke, 42 deterministic captures, 14 store frames, icon, three web pages, web facts, metadata, export preset and CI are in place. Public repository `lm203688/slantyard`, GitHub Pages, 88.1 s review recording attachment, Xcode 27 / iOS 27 SDK archive build 1 (VALID), App Store Connect record 6854561763 and submission cb77a7f0-e4ac-4709-80f9-02549598ec98 are complete. Version 1.0 is WAITING_FOR_REVIEW since 2026-12-31T08:30:01.85Z.

## Identity

- App Store name: Compile Errors: The Slant Yard
- Subtitle draft: Diagonal Line Logic Puzzle
- Bundle ID: com.lixing.compileerrorsslantyard
- SKU: slantyard-ios-001
- Price: USD 2.99 premium
- Category: Games / Puzzle / Board
- Age rating: 4+
- Supply: 174 territories, excluding China mainland
- Status: M3 complete; version 1.0 WAITING_FOR_REVIEW (submitted 2026-12-31T08:30:01.85Z); in-review binary and metadata frozen

## How to play

Every cell of an n x n grid holds one diagonal brace, either `/` or `\`. A clue at a grid joint states exactly how many braces meet there. A joint without a clue must have zero or two braces, never a loose end or a branch, and braces may never form a closed loop. Tap a cell to cycle empty -> slash -> backslash -> empty. A clean solve taps each slash once and each backslash twice.

## Verify locally

```powershell
cd C:\Users\xing\ho-review\slantyard\app
$godot = 'C:\Users\xing\ho-review\godot\win48\Godot_v4.8-stable_win64_console.exe'
python tools\gen_levels.py
python tools\verify_levels.py
& $godot --headless --path . --quit-after 180000 --script tests/test_rules.gd
& $godot --headless --path . --quit-after 300000 --script tests/smoke_ui.gd
$env:SY_SHOT_DIR = "$PWD\shots"; $env:SY_SHOT_TAG = "std"
& $godot --path . --resolution 360x640 --script scripts/capture_shots.gd
python tools\make_icon.py
Copy-Item assets\icon.png web\icon.png -Force
python tools\make_store_shots.py
python tools\make_web_shots.py
python tools\make_contact_sheet.py
python tools\make_web_facts.py
python tools\check_pages.py
```

Expected:
- `WROTE ... data\levels.json`
- `SELFTEST OK` and `VERIFY OK: campaign 90/90, daily 366/366, total 456, all unique`
- `RULE CHECKS: 105796 assertions, 0 failures` and `RULE TEST PASS`
- `UI CHECKS: 21504 assertions, 0 failures` and `UI TEST PASS`
- 14 `SHOT std ... 360x640 err=0` lines, `CAPTURE DONE std`, and capture contact sheets under `docs/`
- 14 store frames (`store/iphone-01..08.png`, `store/ipad-01..06.png`) and two store contact sheets
- `PAGES PASS: 3 pages, 12 gallery shots, ASCII guard, icon, 14 store frames, 42 captures (std/tall/wide), export preset, docs`
- Shared quality gate: `SUMMARY fails=0 warns=0`

## Layout

- `data/levels.json` - 90 campaign bays + 366 daily bays, 8 press notes
- `scenes/Main.tscn` and `scripts/main.gd` - playable portrait UI, save/load, title, coach, bay index, daily, notes, manual, settings, audio
- `scripts/capture_shots.gd` - deterministic 14-screen capture driver for standard, tall and wide tiers
- `tools/gen_levels.py` - deterministic seeded generator and self-check solver
- `tools/verify_levels.py` - independent row-search exhaustive verifier with naive 4x4 cross-check
- `tools/make_contact_sheet.py` - builds the three review capture sheets and two store contact sheets
- `tools/make_icon.py` - renders the 1024x1024 opaque app icon
- `tools/make_store_shots.py` - composes 8 iPhone and 6 iPad App Store frames from real captures
- `tools/make_web_shots.py` - exports 12 gallery JPEGs for the site
- `tools/make_web_facts.py` - derives `docs/web_facts.json` from `data/levels.json`
- `tools/check_pages.py` - validates pages, assets, ASCII guard, export preset and CI
- `scripts/engine.gd` - pure rules, vertex degrees, conflicts, loop detection, hints, ratings
- `tests/test_rules.gd` - headless rule test
- `tests/smoke_ui.gd` - headless pointer-driven UI smoke test solving all 90 bays at par
- `assets/fonts/` - bundled OFL Lato and Share Tech Mono fonts
- `assets/icon.png` and `web/icon.png` - identical 1024x1024 app/web icon
- `shots/`, `shots_tall/`, `shots_wide/` - 14 deterministic captures per tier
- `store/` - 8 iPhone 6.9-inch frames (1320x2868) and 6 iPad 13-inch frames (2064x2752)
- `web/` - icon, OFL fonts and 12 gallery JPEGs
- `index.html`, `privacy.html`, `support.html` - static GitHub Pages site
- `export_presets.cfg` - iOS preset, bundle `com.lixing.compileerrorsslantyard`, minimum iOS 16.0
- `.github/workflows/ci.yml` - `slantyard-ci` tests, captures, composes assets, validates and uploads `slantyard-shots`
- `docs/GDD.md` - design, formal model, data schema, M0/M1/M2 verification records and milestone gates
- `docs/APP_STORE_METADATA_DRAFT.md` - App Store metadata, URLs, privacy and review-notes draft
- `docs/web_facts.json` - machine-generated site facts
- `docs/contact_sheet.png`, `docs/contact_tall.png`, `docs/contact_wide.png` - capture review sheets
- `docs/contact_store_iphone.png`, `docs/contact_store_ipad.png` - store frame review sheets
- `docs/quality_gate.json` - shared quality gate M2 report (fails=0 warns=0)

## Milestones

- M0 complete: design, 456-puzzle data set, independent verification, pure engine and 105,796 rule assertions.
- M1 complete: full portrait UI, save/load, UI smoke with 21,504 assertions and 0 failures, 42 deterministic captures and contact sheets.
- M2 complete: 14 hash-unique store frames, 3 static pages, identical app/web icon, 12 gallery JPEGs, web facts, metadata draft, export preset, CI and shared quality gate fails=0 warns=0.
- M3 complete: repository and Pages live (three pages HTTP 200), CI `slantyard-ci` success, review recording 88.1 s uploaded COMPLETE, Xcode 27 archive workflow run 52929952779 success, build 1 VALID bound to version 1.0, 14/14 screenshots COMPLETE, Data Not Collected published, 174 territories available with CHN excluded, submitted via reviewSubmissions and read back WAITING_FOR_REVIEW.
