# Release Status - Compile Errors: The Slant Yard

## Current state

- Book 16 of Compile Errors: Volume II.
- Version: 1.0 submitted for review.
- Bundle ID: com.lixing.compileerrorsslantyard.
- SKU: slantyard-ios-001.
- App Apple ID: 6854561763.
- Public App Store link: https://apps.apple.com/app/id6854561763 (share after approval).
- App Store Connect version ID: 75483ba4-a9bf-4cb5-8d2c-3c594569df7b.
- Submission ID: cb77a7f0-e4ac-4709-80f9-02549598ec98.
- State: M3 complete; version 1.0 and submission WAITING_FOR_REVIEW since 2026-12-31T08:30:01.85Z. In-review binary and metadata are frozen.
- Platform target: iPhone and iPad, iOS 16.0+, Godot 4.8, Xcode 27 / iOS 27 SDK signed archive (build 1 VALID, minOs 16.0, usesNonExemptEncryption false).
- Price: USD 2.99 premium; supply all territories except mainland China.
- Repository: https://github.com/lm203688/slantyard (public, live).
- Pages: https://lm203688.github.io/slantyard/ (live; index, privacy and support each HTTP 200).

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

## M3 release submission completed

- Repository: public `lm203688/slantyard`; Pages live at https://lm203688.github.io/slantyard/ with index, privacy and support pages HTTP 200. Remote CI `slantyard-ci` run 52924180812 succeeded and uploaded artifact `slantyard-shots` (18312588797). A follow-up push added the application icon config and updated the commit; Pages rebuilt.
- Review recording: review-lab x11-demo run 52924818159 succeeded (artifact 18312148961); trimmed recording `slantyard-1.0-review-recording.mp4` is 88.1 s, 720x1280, 20 fps, 1,157,580 bytes, MD5 ffbf1da113cae23447659d022bc9f167. App Store review attachment fcf0b3c0-afcf-41d1-a233-36e343631d0c is COMPLETE. Final review notes are 3,997 ASCII characters with all seven Guideline 2.1 answers, the recording section, no pending text, demoAccountRequired false.
- Archive: `slantyard-ios-archive.yml` in `lm203688/followdeck-ios` pinned `xcode-27` with Xcode 27 / iOS 27 SDK guard. First run 52929325258 failed because project.godot lacked config/icon; adding `config/icon="res://assets/icon.png"` fixed export and run 52929952779 succeeded end to end.
- Build: 1 (9de9a691-7c78-4cb3-9298-24734df39ce3) reached VALID, minOs 16.0, usesNonExemptEncryption false, and was bound to version 1.0.
- App Store Connect record 6854561763: bundle com.lixing.compileerrorsslantyard, SKU slantyard-ios-001, price USD 2.99, GAMES/GAMES_PUZZLE/GAMES_BOARD, age 4+, copyright 2026 Xing Li, 14/14 screenshots COMPLETE (8 iPhone 6.7-inch + 6 iPad 13-inch), Data Not Collected published, 175 territory rows with 174 available and only CHN off.
- Submission cb77a7f0-e4ac-4709-80f9-02549598ec98: submitted 2026-12-31T08:30:01.85Z; submission state WAITING_FOR_REVIEW; version appStoreState and appVersionState WAITING_FOR_REVIEW.

## Next gates

- Monitor App Store Connect read-only while version 1.0 is WAITING_FOR_REVIEW; do not edit the in-review binary or metadata.
- On READY_FOR_SALE: tell the user, share https://apps.apple.com/app/id6854561763, run the Windows local backup into the SlantYard folder under the existing Windows iOS game backup root on Desktop (zip plus extracted tree, excluding .git, .godot, build caches and all secrets/tokens), and update the backup manifest and checksum JSON.
- On rejection: read the review detail, submission messages and reviewer feedback, fix the cited items, and resubmit.

## Constraints

- English only across UI, comments, metadata and pages.
- Zero cost, offline, no ads, no in-app purchases, no accounts, no third-party SDK.
- Xcode 27 / iOS 27 SDK for new builds; Godot 4.8; iOS 16.0 deployment target.
- Never edit an in-review binary or metadata while waiting for review.
- Every new build is GAMES category only; do not touch utility or calculator apps.
- No passwords, tokens, cookies, verification codes or private keys in any file, log or report.
