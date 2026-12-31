# Release Status - Compile Errors: The Slant Yard

## Current state

- Book 16 of Compile Errors: Volume II.
- Version: 1.0 planned.
- Bundle ID: com.lixing.compileerrorsslantyard.
- SKU: slantyard-ios-001.
- App Apple ID: not yet created.
- Public App Store link: not yet assigned.
- App Store Connect version ID: not yet created.
- Submission ID: not yet created.
- State: M2 complete locally; M3 not started.
- Platform target: iPhone and iPad, iOS 16.0+, Godot 4.8, planned Xcode 27 / iOS 27 SDK signed archive.
- Price: USD 2.99 premium; supply all territories except mainland China.
- Repository: planned https://github.com/lm203688/slantyard (not yet created).
- Pages: planned https://lm203688.github.io/slantyard/ (not yet published).

## M0 local verification completed

- Generator `tools/gen_levels.py` deterministic seeds 20270117 (campaign) and 20270118 (daily); wrote 90 campaign bays + 366 daily bays + 8 press notes.
- Tiers: campaign 5x5 15, 6x6 30, 7x7 45; daily 5x5 122, 6x6 122, 7x7 122.
- Clue counts: floors 10:5, 11:5, 12:10, 13:5, 14:8, 15:12, 16:12, 17:12, 18:7, 19:7, 20:7; daily 11:122, 15:122, 17:122.
- Independent verifier `tools/verify_levels.py`: `SELFTEST OK: row search matches naive 4x4 brute force on 5 boards`; `VERIFY OK: campaign 90/90, daily 366/366, total 456, all unique`.
- Godot rule test `tests/test_rules.gd`: `RULE CHECKS: 105796 assertions, 0 failures`, `RULE TEST PASS`.
- Contract: empty -> slash -> backslash -> empty; numbered vertex exact degree; unnumbered vertex degree 0 or 2; no closed loops; par equals slash count plus twice backslash count; budget par + 10.

## M1 local verification completed

- Playable files: `scenes/Main.tscn`, `scripts/main.gd`, `scripts/capture_shots.gd`, `tests/smoke_ui.gd`, `tools/make_contact_sheet.py`; bundled fonts in `assets/fonts/`; save file `user://slant_yard_save.json`.
- Screens: title, first-run coach, campaign game, six-chapter bay index, daily bay, eight press notes in two pages, note detail, manual, settings, solved overlay, failed overlay; undo, restart, hint, sound and armed erase included.
- UI smoke `tests/smoke_ui.gd`: `UI CHECKS: 21504 assertions, 0 failures`, `UI TEST PASS`; all 90 campaign bays solved by real pointer taps at par with TRUE BRACE; daily today, end date and out-of-range fallback covered; responsive layout checked at 360x640, 360x780 and 480x640.
- Geometry: at 360 width cells are 54.0 px (5x5), 53.0 px (6x6) and 45.43 px (7x7); all buttons and cells at least 44 px, inside viewport, non-overlapping.
- Captures: 14 PNGs in each of `shots/` (360x640), `shots_tall/` (360x780) and `shots_wide/` (480x640), 42 total; contact sheets `docs/contact_sheet.png`, `docs/contact_tall.png`, `docs/contact_wide.png` inspected with no clipping or overlap. Bay 8 mid-game shows the coral conflict cue and `JOINT ROW 2 COL 5 OVERFULL.` message.
- Shared quality gate: `SUMMARY fails=0 warns=1`; Q9 store frames WARN only because M2 has not built store frames yet; report at `docs/quality_gate_m1.json`.

## M2 local verification completed

- Icon: `tools/make_icon.py` wrote `assets/icon.png` (1024x1024 RGB); `web/icon.png` is a byte-identical copy (same SHA-256). Web fonts in `web/fonts/` are Lato Regular/Semibold/Bold/Black, Share Tech Mono and OFL-Lato.txt.
- Store frames: `tools/make_store_shots.py` wrote `store/iphone-01..08.png` (1320x2868) and `store/ipad-01..06.png` (2064x2752), 14 hash-unique frames. Frame 1 on iPhone is live gameplay of bay 8 midway with HUD; frame 1 on iPad is live gameplay of bay 16 midway. Contact sheets `docs/contact_store_iphone.png` and `docs/contact_store_ipad.png` inspected with no clipping or overlap.
- Web: `index.html`, `privacy.html`, `support.html` are static English pages with no script and no external URL; 12 gallery JPEGs in `web/shots/`; `docs/web_facts.json` generated from `data/levels.json`.
- Metadata: `docs/APP_STORE_METADATA_DRAFT.md` with identity, 127-char promotional text, description, 74-char keywords, planned URLs, privacy, 3,743-char Guideline 2.1 review-notes draft and screenshot inventory.
- Config: `export_presets.cfg` (iOS, bundle `com.lixing.compileerrorsslantyard`, team `98KA35Y747`, minimum iOS 16.0, project-only export); `.github/workflows/ci.yml` (`slantyard-ci`, artifact `slantyard-shots`) carries every invoked tool.
- Checks: `python tools/check_pages.py` printed `PAGES PASS: 3 pages, 12 gallery shots, ASCII guard, icon, 14 store frames, 42 captures (std/tall/wide), export preset, docs`. Shared quality gate printed `SUMMARY fails=0 warns=0`; saved report `docs/quality_gate.json`.

## Next gates

- M3: repository, Pages, review recording attachment, Xcode 27 signed archive/build, App Store Connect setup, submission WAITING_FOR_REVIEW.

## Constraints

- English only across UI, comments, metadata and pages.
- Zero cost, offline, no ads, no in-app purchases, no accounts, no third-party SDK.
- Xcode 27 / iOS 27 SDK for new builds; Godot 4.8; iOS 16.0 deployment target.
- Never edit an in-review binary or metadata while waiting for review.
- Every new build is GAMES category only; do not touch utility or calculator apps.
- No passwords, tokens, cookies, verification codes or private keys in any file, log or report.
