# Game Design Document - Compile Errors: The Slant Yard (Book 16)

Status: M3 complete - version 1.0 submitted and WAITING_FOR_REVIEW. Date: 2026-12-31. Engine target: Godot 4.8 / Xcode 27 iOS 27 SDK, iPhone and iPad portrait, iOS 16.0+.

## 1. Identity

- Series: Compile Errors: Volume II, Book 16.
- App name: `Compile Errors: The Slant Yard` (30 characters, App Store limit 30).
- Subtitle draft: `Diagonal Line Logic Puzzle` (26 characters).
- Bundle ID: `com.lixing.compileerrorsslantyard`.
- SKU: `slantyard-ios-001`.
- Price: USD 2.99 premium buyout.
- Category: Games / Puzzle / Board (GAMES, GAMES_PUZZLE, GAMES_BOARD).
- Age rating: 4+.
- Languages: English only across UI, comments, metadata and pages.
- Privacy and connectivity: offline, no ads, no in-app purchases, no accounts, no analytics, no third-party SDK; Data Not Collected.
- Supply: 174 App Store territories, mainland China excluded.
- Installment theme: Pellhaven Slipway, a pre-dawn timber yard where wet cedar frames are restored with diagonal chalk braces. Sage-mist greens, weathered cedar panels, chalk cream, sea-glass mint, coral warning and brass details. Deliberately unlike Book 14's blueprint floor and Book 15's midnight observatory star ledger.
- Original fiction: Pellhaven Slipway, foreman Maren Tull, all bays, notes and characters are invented for this game and refer to no real yard, institution, person, event or document.

## 2. Puzzle family choice

Books 01 through 15 used: seven-segment stroke toggles, date zero padding, odd-coin search, token repair, wheel ciphers, dish diffusion, mirror light paths, skyscrapers, tents and trees, Shikaku, missing-zero subset sums, row-rotation column sums, Futoshiki, Akari and Star Battle.

Book 16 needed a fresh family outside the Latin-square, shading, light-path and star-placement groups. Chosen family: **Slant (Gokigen Naname diagonal-line placement)**. Every cell of an n x n grid carries one diagonal brace, either `/` or `\`. Numbered joints around the grid state exactly how many braces meet there; unnumbered joints must carry zero or two braces; braces may never close into a loop.

Rejected alternatives:
- Hashiwokakero (Bridges): connecting numbered islands with single or double spans is graph building, but long multi-cell bridges need drag or endpoint selection, which complicates the calm one-tap model and 44 px hit-target guarantee.
- Slitherlink: the loop itself is the goal, and edges between lattice dots would need thin edge hit targets below 44 logical pixels on 360-wide 5x5 to 7x7 boards.
- Masyu: also edge/loop based, rules are harder to explain in one glance and overlap Slitherlink's loop-drawing interface.
- Hitori, Nurikabe, Tapa: shading/partition families overlap Akari, Tents and Star Battle visual language.
- Kakuro/Killer: arithmetic sums were already rejected for Book 15 and overlap Book 11's ledger arithmetic.
- Hidato/Numberlink: sequential path filling overlaps Slipped Rows and Out of Order's number-grid reading more than a diagonal line family does.

Why Slant fits: every cell is a single large tap target (at 360 width a 7x7 board leaves about 48 px per cell, clearing 44 px), the rules fit in three sentences, and the diagonal-brace theme gives a distinct visual silhouette from every prior book.

## 3. Rules and formal model

Let a puzzle be `(n, C, s)` where `n in {5,6,7}`, `C` is a map from grid vertices `(vr, vc) in [0..n]^2` to an integer clue `0..4`, and `s: cells -> {SLASH, BACK}` is a planted solution. Vertices are grid intersections; cells are squares between four vertices.

1. Each cell holds state empty (0), slash `/` (1) or backslash `\` (2). A slash connects its bottom-left vertex `(r+1,c)` to its top-right vertex `(r,c+1)`; a backslash connects its top-left vertex `(r,c)` to its bottom-right vertex `(r+1,c+1)`.
2. Tapping a cell cycles `empty -> slash -> backslash -> empty`. There are no prefilled cells.
3. The degree of a vertex is the number of incident braces (0..4), counting a slash from the cell below-left or above-right and a backslash from the cell above-left or below-right.
4. A numbered vertex in `C` must have degree exactly equal to its clue. A numbered clue may be 0, 1, 2, 3 or 4.
5. An unnumbered vertex must have degree 0 or 2. Degree 1, 3 or 4 at an unnumbered vertex is invalid, so a brace may not end loose or branch except where a clue permits it.
6. Braces may not form a closed loop. Valid braces form acyclic paths (and isolated braces attached to legal endpoints).
7. A puzzle is solved when every cell holds a brace, every clue is met, every unnumbered vertex has degree 0 or 2, and no loop exists. Every stored puzzle has exactly one solution.
8. There is no timer, life or fail state. Undo reverts the last tap (one orientation step) and refunds one tap; Restart clears every cell. Hint names the first cell whose state differs from the stored solution and how many taps it needs (one or two); it highlights the cell without changing it or charging taps.
9. Because the cycle is empty -> slash -> back -> empty, a clean solve needs one tap for every slash cell and two taps for every backslash cell. `par = #slash + 2 * #back = n*n + #back`. `budget = par + 10`; at `taps >= budget` new taps are blocked until Undo or Restart. Ratings: `TRUE BRACE` at `taps <= par`; `STEADY BRACE` at `par < taps <= par + 6`; `STRAINED BRACE` at `par + 6 < taps <= budget`; `SPLIT BRACE` above budget.
10. Live conflict flags (non-blocking hints to the player): a numbered vertex whose current degree already exceeds its clue; a numbered vertex that is fully surrounded and still below its clue; an unnumbered vertex with degree 2 or more that is over 2, or a fully surrounded unnumbered vertex with degree 1; and any cell lying on a currently closed loop.

## 4. Content structure

- Campaign: 90 bays across 6 chapters of 15 bays. Chapter titles: First Braces, The Sawpit, Cross Ties, The Long Shave, The Keel Line, Launch Tide.
- Tier ladder: bays 1-15 are 5x5; bays 16-45 are 6x6; bays 46-90 are 7x7.
- Clue-count ladder (fewer clues is harder): 5x5 bays target 12 clues for bays 1-5, 11 for 6-10 and 10 for 11-15; 6x6 bays descend from 17 clues to 12 across three groups; 7x7 bays descend from 20 clues to 14 across seven groups.
- Daily puzzle: 366 seeded puzzles covering 2027-01-01 through 2028-01-01 inclusive; tiers cycle 5x5, 6x6 and 7x7 by day; clue targets 11, 15 and 17 respectively.
- Press notes: 8 unlockable notes at bays 1, 12, 26, 40, 54, 68, 80 and 90, telling the night apprentice's shift at Pellhaven Slipway before the dawn launch.
- Save file: local only, planned `user://slant_yard_save.json`; stores completed bays, best taps and ratings, daily dates completed, notes unlocked, sound preference and tutorial-seen flag. No network and no account.

## 5. Data schema

`data/levels.json` top-level keys:
- `meta`: title, series, book 16, campaign_count 90, daily_count 366, daily_start `2027-01-01`, daily_end `2028-01-01`, chapter_titles 6, tiers 3.
- `chapters`: six objects with `index` and `title`.
- `notes`: eight objects with `id` (`n01`..`n08`), `kicker`, `title`, `unlock_page` 0..7, `floor`, `body` (plain ASCII prose with `\n\n` paragraph breaks).
- `floors`: 90 objects with `id` (`floor_01`..`floor_90`), `n` 5/6/7, `index` 1..90, `chapter` 0..5, `no` 1..15, `name` (`Bay 01`..`Bay 90`), `note` when this bay unlocks a note, `clues` sorted list of `[vr, vc, k]`, `par`, `budget` (`par + 10`), `solution` flat list of length `n*n` using 1=slash and 2=backslash.
- `daily`: 366 objects with `id` (`daily_YYYY-MM-DD`), `date` ISO date, `day` 1..366, plus the same puzzle fields (`n`, `clues`, `par`, `budget`, `solution`).

## 6. UI, readability and audio direction (implemented in M1)

- Portrait layout 360x640 reference, expanding on taller phones and iPad; board centered and sized so every cell on a 7x7 bay at 360 width is at least 44 logical pixels. Keep all tappable cells and buttons at least 44x44 with no overlap.
- Palette: background `#101a17`, panel `#182620`, panel-high `#22352c`, line `#456052`, chalk `#f0ead8`, mint `#8fd6b4`, coral `#f0a48c`, brass `#d8b36a`, ink `#13201b`. Clue badges are chalk discs with dark ink digits; braces are thick chalk strokes for slash and mint strokes for backslash, with a dark shadow, so orientation is clear by geometry as well as color.
- HUD: chapter numeral and `FRAME I / BAY 01 / 90` (or `DAILY BAY / 01 JAN 2027`); inside the bay card `BRACES 00/25  TAPS 00/47`, `PAR 37`; a message line below the card for hint text, conflict warnings (`JOINT ROW r COL c OVERFULL.`, `JOINT ROW r COL c UNFILLED.`, `JOINT ROW r COL c LOOSE END.`, `CLOSED LOOP. UNDO A BRACE.`), undo feedback and `TAPS SPENT. UNDO A TAP OR RESTART.`; solved overlay shows rating (`TRUE BRACE`, `STEADY BRACE`, `STRAINED BRACE` or `SPLIT BRACE`), taps and par.
- Screens captured in M1: title, coach card, bay 1 fresh, bay 8 mid-game with mixed braces and conflict cue, bay 8 solved overlay, bay 16 6x6, bay 61 7x7, bay 90 final 7x7, bay index with six chapter tabs, press notes page 1, note detail, manual, daily bay and settings (14 screens at each of standard 360x640, tall 360x780 and wide 480x640).
- Audio: synthesized runtime tones only; soft click for navigation/undo, woodblock tap for cell cycling, low chime for bay restored, muted knock for blocked taps or conflicts; mute toggle in Settings.

## 7. Book 15 retrospective readback

Book 15 (`Compile Errors: The Star Chart`) M3 is complete and WAITING_FOR_REVIEW; its pre-launch retrospective (GDD section 10, commit 28d0222 in `lm203688/starchart`) was read before coding Book 16. Carried-forward gates applied here:
- Fresh family outside Latin-square, shading, light-path, rotor and star-placement groups, with rejected alternatives documented.
- Independent verifier separate from generator solver; small-board cross-check against naive brute force before trusting uniqueness claims.
- At least 30,000 rule assertions; every cell and button >=44 px at three viewports; first meaningful move within two taps; first-run coach <=120 chars.
- 14 captures at three tiers, 14 hash-unique store frames with frame 1 live gameplay, web facts from source data, shared quality gate fails=0 warns=0, check_pages PASS with ASCII guard.
- CI workflow includes every generator it invokes from commit 1; write workflow once and dispatch directly to avoid runner contention; review notes programmed to 3,500-3,999 ASCII chars with recording paragraph appended before upload; omit build-bound `whatsNew` for first 1.0; freeze binary and metadata while in review.

## 8. M0 verification record

- Generator: `tools/gen_levels.py`, deterministic seeds `20270117` (campaign) and `20270118` (daily). Each puzzle starts from random planted diagonal braces; simulated annealing reduces odd/non-0/2 vertex count while keeping the brace graph acyclic and balancing slash/backslash; those mandatory vertices become clues, optional 0/2 clues top up to the tier's clue target; the generator's domain-propagation solver asserts uniqueness.
- Data output: `data/levels.json`, 90 campaign bays + 366 daily bays. Tier distribution: floors 5x5 15, 6x6 30, 7x7 45; daily 5x5 122, 6x6 122, 7x7 122.
- Clue count distribution: floors 10:5, 11:5, 12:10, 13:5, 14:8, 15:12, 16:12, 17:12, 18:7, 19:7, 20:7; daily 11:122, 15:122, 17:122.
- Independent verifier: `tools/verify_levels.py` does not import the generator. It exhaustively searches row patterns (2^n per row), checks every vertex as soon as its incident cells are assigned, rejects cycles, compares its count to a naive 4x4 full-grid brute force on 5 sample boards (`SELFTEST OK`), and confirms all 456 stored puzzles have exactly one solution matching the stored answer. Output: `VERIFY OK: campaign 90/90, daily 366/366, total 456, all unique`.
- Pure Godot engine: `scripts/engine.gd` implements cell cycling, par calculation, vertex degree, vertex completeness, conflict vertices/cells, loop detection, solved check, stored-solution match, hint progression with tap cost, ratings, budget gate and bookkeeping.
- Godot rule test: `tests/test_rules.gd` passed `RULE CHECKS: 105796 assertions, 0 failures` and `RULE TEST PASS`. It checks every vertex of every stored puzzle, clue/unumbered constraints, opening state, cycle order, par minimality via hint walk on sample floors/daily, single-brace flip breakage, loop handling on a 2x2 diamond, overfull/deficit/unnumbered conflict branches, ratings and budget.
- Not yet done at M0: full screen UI, UI smoke test, 14-screen captures, contact sheets, store frames, icon, web pages, metadata draft, export preset, CI, remote repository, archive, App Store Connect and submission. No approval or launch is claimed.

## 8a. M1 verification record

- Implemented files: `scenes/Main.tscn`, `scripts/main.gd`, `scripts/capture_shots.gd`, `tests/smoke_ui.gd`, `tools/make_contact_sheet.py`, bundled OFL fonts under `assets/fonts/`; `project.godot` now names `res://scenes/Main.tscn` as the main scene. Save path is `user://slant_yard_save.json`.
- UI scope: title, first-run coach, campaign game with four-way clue badges on grid vertices, six-chapter bay index, daily bay, eight press notes in two pages, note detail, manual, settings, solved overlay, failed overlay, undo, restart, hint, sound toggle and armed erase. All artwork is drawn in code; audio is synthesized at runtime.
- Board geometry: cells have no gap so the vertex clues sit exactly on brace endpoints. At the 360-wide base canvas the nominal cell is 54.0 px for 5x5, 53.0 px for 6x6 and 45.43 px for 7x7, all above 44 px; the hit rectangles tile the grid without overlap.
- UI smoke `tests/smoke_ui.gd`: `UI CHECKS: 21504 assertions, 0 failures`, `UI TEST PASS`. It covers the first-run coach, three-state cycle and four-step undo refund, hint without charge, a pointer-tap par solve of bay 1, budget exhaustion with undo rescue and restart, all title/index/manual/notes/detail/settings flows, daily solve with today, end-date and out-of-range fallback, responsive geometry at 360x640, 360x780 and 480x640, every one of the 90 campaign bays solved by real pointer taps at par with `TRUE BRACE`, and the armed erase reset.
- Captures: `scripts/capture_shots.gd` wrote 14 PNGs in each of `shots/` (360x640), `shots_tall/` (360x780) and `shots_wide/` (480x640), 42 total. Bay 8 mid-game deliberately shows a wrong brace, coral conflict outlines on the affected cell and joint, and the `JOINT ROW 2 COL 5 OVERFULL.` warning. Contact sheets `docs/contact_sheet.png`, `docs/contact_tall.png` and `docs/contact_wide.png` were inspected by eye; no clipping or overlap was found.
- Shared quality gate `godot_quality_gate.py`: Q2 tap targets PASS (23 button declarations, 0 below 44, range 46-50), Q3 contrast PASS, Q1 first frame PASS, Q4 uniqueness PASS (14/14 at each tier), Q5 guidance PASS, Q6 rescue PASS, Q8 hooks PASS, Q10 cleanliness PASS, Q9 store frames WARN only because M2 store frames are not built yet; `SUMMARY fails=0 warns=1`. The saved report is `docs/quality_gate_m1.json`.

## 8b. M2 verification record

- Icon: `tools/make_icon.py` wrote `assets/icon.png` (1024x1024 RGB): cedar-green rounded plaque with brass rim and mint inlay, an opaque 4x4 braced frame in alternating chalk slashes and mint backslashes, brass knot markers and a small brass pull bar. `web/icon.png` is a byte-identical copy (same SHA-256). The web fonts folder carries Lato Regular/Semibold/Bold/Black, Share Tech Mono and OFL-Lato.txt.
- Store frames: `tools/make_store_shots.py` composed 8 iPhone 6.9-inch frames (`store/iphone-01..08.png`, 1320x2868) from `shots_tall/` and 6 iPad 13-inch frames (`store/ipad-01..06.png`, 2064x2752) from `shots_wide/`. The style is cedar green with diagonal yard hatching, sawdust specks, brass device frames and soft mint/brass glows. Frame 1 on iPhone is real gameplay of bay 8 midway with the live brace count and tap count; frame 1 on iPad is real gameplay of bay 16 midway. All 14 frames are pairwise hash-unique. Review sheets `docs/contact_store_iphone.png` and `docs/contact_store_ipad.png` were inspected by eye; no clipping or overlap was found.
- Web and facts: `tools/make_web_shots.py` exported 12 gallery JPEGs (360x640, 12/12 unique) into `web/shots/`. `tools/make_web_facts.py` generated `docs/web_facts.json` from `data/levels.json` (form1: 12 clues, par 37, budget 47, hint ROW 1 COL 1: TAP ONCE FOR /.; form8: 11 clues, par 37; form16: 17 clues, par 51; form61: 18 clues, par 72; form90: 14 clues, par 73; daily 2027-01-01: 11 clues, par 38; daily 2028-01-01: 17 clues, par 77; notes carry unlock bays 1, 12, 26, 40, 54, 68, 80, 90).
- Pages and metadata: `index.html`, `privacy.html` and `support.html` are static English pages with no script and no external URL; they carry the cedar/mint/brass palette, 15 images on index (brand icon, two hero captures and 12 gallery shots), support contact, rules, ratings, six frames, eight Press Notes, daily bay facts and Data Not Collected privacy wording. `docs/APP_STORE_METADATA_DRAFT.md` records identity, promotional text (127 chars), description, keywords (74 chars), planned URLs, privacy, a 3,743-character Guideline 2.1 review-notes draft with no pending text, and screenshots.
- Shipping config: `export_presets.cfg` declares iOS, bundle `com.lixing.compileerrorsslantyard`, team `98KA35Y747`, version 1.0 (1), minimum iOS 16.0, phone/tablet family, project-only export and the cedar boot colour. `.github/workflows/ci.yml` (`slantyard-ci`) imports, boots, runs both Godot tests, renders the icon, copies web assets, captures std/tall/wide with `SY_SHOT_DIR`/`SY_SHOT_TAG`, composes frames/shots/contact sheets/facts, runs `check_pages.py`, and uploads the `slantyard-shots` artifact; every invoked tool is committed.
- Verification: `python tools/check_pages.py` printed `PAGES PASS: 3 pages, 12 gallery shots, ASCII guard, icon, 14 store frames, 42 captures (std/tall/wide), export preset, docs`. Shared quality gate `godot_quality_gate.py` printed `SUMMARY fails=0 warns=0`: Q2 PASS 23 buttons 0 below 44 (range 46-50); Q3 PASS; Q1 PASS luma 48.9/43.9 black 0.000; Q4 PASS store 14/14, std 14/14, tall 14/14, wide 14/14, web 12/12; Q5 PASS; Q6 PASS; Q8 PASS; Q9 PASS iphone=8 ipad=6; Q10 PASS. Saved report: `docs/quality_gate.json`.

## 9. Milestones and acceptance gates

### M0 - design and data (complete)

- Read Book 15 retrospective first; choose Slant as a family not used by Books 01-15; document rejected alternatives and original setting.
- Generate 90 campaign + 366 daily puzzles with independent exhaustive uniqueness verification; all stored puzzles have exactly one solution matching the stored answer.
- Pure Godot engine plus rule tests >=30,000 assertions with 0 failures (actual 105,796).

### M1 - playable UI and UI smoke (complete)

- Portrait Godot UI on `engine.gd`: `scenes/Main.tscn`, `scripts/main.gd`, save file, title, coach, campaign, six-chapter bay index, daily, press notes (8), note detail, manual, settings, solved overlay, failed overlay, hint/undo/restart and synthesized audio.
- Every cell and button at least 44x44 logical pixels, inside viewport, pairwise non-overlapping on standard 360x640, tall 360x780 and wide 480x640. First meaningful move within two taps; first-run coach <=120 chars.
- UI smoke test solves every campaign bay at par by real pointer taps with 0 failures, covers the daily today date, end date and out-of-range fallback, loop/conflict branches, undo/restart refunds, budget lock, hint highlight without charging taps, notes unlock/detail, save/load and settings. Target >=20,000 assertions; actual 21,504.
- Produce 14 deterministic captures at each of three tiers (42 total), inspect contact sheets by eye, no clipping or overlap.

### M2 - release visuals, pages and metadata (complete)

- Compose 8 iPhone 6.9-inch (1320x2868) and 6 iPad 13-inch (2064x2752) store frames from real captures; hash-unique, first frame live gameplay with HUD.
- Create 3 web pages (index, privacy, support), 12 gallery JPEG shots, web icon identical to app icon, machine-generated website facts and local metadata draft.
- Shared quality gate fails=0 warns=0; `check_pages.py` PASS including ASCII guard across pages, docs and scripts; export preset with bundle `com.lixing.compileerrorsslantyard` and iOS 16.0 minimum; CI workflow carries every tool it invokes.

### M3 - repository, archive, App Store Connect and submission (complete)

- Repository `lm203688/slantyard`, Pages `https://lm203688.github.io/slantyard/`, CI artifact verified, all pages HTTP 200.
- Review recording via review-lab x11-demo covering coach, brace cycling, conflict cue, undo, restart, hint, a par clean solve, a 7x7 bay, bay index, notes, manual, daily and settings; blackdetect trim, visual contact sheet, attachment COMPLETE.
- Final review notes 3,500-3,999 ASCII characters with all seven Guideline 2.1 answers, no pending text, demoAccountRequired false.
- Archive workflow pinned xcode-27 with Xcode>=27 / iOS 27 SDK guard, Godot 4.8, archive-export-verify-upload; Build VALID, minOs 16.0, usesNonExemptEncryption false; build bound to version 1.0.
- App Store Connect record: price $2.99, GAMES/GAMES_PUZZLE/GAMES_BOARD, 4+, rights `DOES_NOT_USE_THIRD_PARTY_CONTENT`, copyright `2026 Xing Li`, 14/14 screenshots COMPLETE, Data Not Collected published, 174 territories available excluding CHN only.
- Submit via reviewSubmissions and read back both version and submission WAITING_FOR_REVIEW; freeze the in-review binary and metadata.

### Release aftermath

- On READY_FOR_SALE: tell the user, share `https://apps.apple.com/app/id6854561763`, perform Windows local backup to the SlantYard folder under the existing Windows iOS game backup root on Desktop (zip plus extracted tree, excluding .git, .godot, build caches and all secrets/tokens), update backup manifest and checksum JSON, then calibrate the retrospective with real App Store Connect data only.

## 10. Release record

- PASS M0: deterministic generator wrote 90 campaign bays and 366 daily bays; tiers campaign 15/30/45, daily 122/122/122.
- PASS M0: independent row-search verifier passed 4x4 naive brute-force selftest on 5 boards; `VERIFY OK: campaign 90/90, daily 366/366, total 456, all unique`.
- PASS M0: Godot rules engine and test `RULE CHECKS: 105796 assertions, 0 failures`, `RULE TEST PASS`.
- PASS M1: playable portrait UI, save/load, `UI CHECKS: 21504 assertions, 0 failures`, 42 deterministic captures (14 x 3 tiers) and contact sheets.
- PASS M1: shared quality gate fails=0; only Q9 store frames remains WARN until M2 builds them.
- PASS M2: icon 1024x1024 RGB, 14 hash-unique store frames (8 iPhone 1320x2868 + 6 iPad 2064x2752, first frames live gameplay), 12 gallery JPEGs, web icon SHA-256 identical to app icon.
- PASS M2: index/privacy/support pages, `docs/web_facts.json` from source data, `docs/APP_STORE_METADATA_DRAFT.md` with 127-char promotional text, 74-char keywords and 3,743-char review-notes draft.
- PASS M2: `check_pages.py` PAGES PASS including ASCII guard; shared quality gate fails=0 warns=0; export preset bundle `com.lixing.compileerrorsslantyard`, iOS 16.0; CI `slantyard-ci` carries all tools and uploads `slantyard-shots`.
- PASS M3: public repository lm203688/slantyard, Pages live with index/privacy/support HTTP 200, CI run 52924180812 success; later icon-config fix commit a7a06e69afbd08779a52d646180023b407cbd0ed pushed.
- PASS M3: review recording 88.1 s (720x1280, 20 fps, 1,157,580 bytes, MD5 ffbf1da113cae23447659d022bc9f167); ASC attachment fcf0b3c0-afcf-41d1-a233-36e343631d0c COMPLETE; review notes 3,997 chars, demoAccountRequired false.
- PASS M3: Xcode 27 archive run 52929952779 success after fixing missing project.godot application icon config in failed run 52929325258; build 1 id 9de9a691-7c78-4cb3-9298-24734df39ce3 VALID, minOs 16.0, usesNonExemptEncryption false, bound to version 1.0.
- PASS M3: ASC app 6854561763, version 75483ba4-a9bf-4cb5-8d2c-3c594569df7b, 14/14 screenshots COMPLETE, price USD 2.99, categories GAMES/GAMES_PUZZLE/GAMES_BOARD, age 4+, privacy Data Not Collected published, 174 available territories with only CHN off.
- PASS M3: submission cb77a7f0-e4ac-4709-80f9-02549598ec98 submitted 2026-12-31T08:30:01.85Z; submission, appStoreState and appVersionState all read back WAITING_FOR_REVIEW.

## 11. Retrospective

### Verified production facts through submission

- Scope: pre-launch retrospective based on verified build, capture, ASC and submission facts. Market demand, conversion, retention and rating outcomes are hypotheses until App Store Connect reports real launch data.
- M0/M1 rules: 105,796 rule assertions with 0 failures; 21,504 UI assertions with 0 failures including pointer solves of all 90 campaign bays at par; independent row-search verifier matched naive 4x4 brute force on 5 boards and passed campaign 90/90, daily 366/366, total 456 unique.
- M2 release assets: 14 hash-unique store frames (8 iPhone 1320x2868 + 6 iPad 2064x2752), 12 gallery JPEGs, 42 captures across std/tall/wide, shared quality gate fails=0 warns=0, PAGES PASS including ASCII guard.
- Repository: lm203688/slantyard, CI run 52924180812 succeeded with artifact slantyard-shots 18312588797; final docs push commit 4d0c15b9c936ecd56d8ad47cdd19d77db5f26ef6, CI run 52932018747 and Pages build run 52932016720 succeeded; root/privacy/support pages returned 200 with lengths 26437/7337/13123.
- Review recording: review-lab x11-demo run 52924818159, artifact 18312148961; final slantyard-1.0-review-recording.mp4 is 88.1 s, 720x1280, 20 fps, 1,157,580 bytes, MD5 ffbf1da113cae23447659d022bc9f167; 14-frame contact sheet inspected; ASC attachment fcf0b3c0-afcf-41d1-a233-36e343631d0c COMPLETE; review notes 3,997 ASCII characters, demoAccountRequired false.
- Archive: first run 52929325258 failed at Export iOS Xcode project because project.godot lacked config/icon (Godot reported Invalid icon icons/settings_58x58). Added config/icon="res://assets/icon.png", pushed commit a7a06e69afbd08779a52d646180023b407cbd0ed and re-dispatched; run 52929952779 succeeded on xcode-27.
- Build: 1, id 9de9a691-7c78-4cb3-9298-24734df39ce3, VALID, minOs 16.0, usesNonExemptEncryption false, bound to version 1.0.
- ASC: app 6854561763; version 75483ba4-a9bf-4cb5-8d2c-3c594569df7b; price USD 2.99; GAMES/GAMES_PUZZLE/GAMES_BOARD; FOUR_PLUS; copyright 2026 Xing Li; 14/14 screenshots COMPLETE; Data Not Collected published; 175 territory rows with 174 available and only CHN off.
- Submission: cb77a7f0-e4ac-4709-80f9-02549598ec98 submitted 2026-12-31T08:30:01.85Z; submission, appStoreState and appVersionState read back WAITING_FOR_REVIEW.

### What worked

- Single-source deterministic level generation plus an independent exhaustive verifier with a brute-force cross-check made uniqueness auditable before UI work.
- One capture harness at three viewport tiers fed store frames, web shots and contact sheets from the same inspected truth; fixing Bay 08 once propagated everywhere after regeneration.
- A real review-lab driver covered coach, brace cycling, overfull conflict, undo, hint, two par solves, Bay Index, Press Notes, manual, daily and settings in one 88.1 s continuous session, then a 14-frame contact sheet confirmed all screens rendered cleanly before upload.
- Programmed notes budget and submit-time server readbacks asserted recording COMPLETE, 14/14 screenshots COMPLETE, 174/175 territories on with only CHN off, then verified submission and version states after PATCH.

### Friction and fixes

- Project icon config gap: a valid export_presets.cfg and a 1024x1024 assets/icon.png are not enough when project.godot omits application/config/icon; Godot iOS export aborts on default icon paths. Fix: set config/icon="res://assets/icon.png" in project.godot before the first archive and add a preflight assertion.
- First Bay 08 mid-game capture showed a generic UNFILLED state instead of the intended coral conflict cue; re-shot the mid-game state and regenerated contact sheets/store frames so JOINT ROW 2 COL 5 OVERFULL is visible. Fix: capture semantic states explicitly and regenerate all downstream media whenever one state is re-shot.
- Raw review recording was 100.0 s with about 4.55 s head black and about 7.3 s tail black; trimming and re-encoding produced the 88.1 s attachment with recorded dimensions, duration and MD5. Fix: always run blackdetect, trim, hash and inspect a contact sheet before upload.
- Repository docs are ASCII-only: a non-ASCII backup path was caught by check_pages.py before push; use ASCII path descriptions in repo docs and keep localized paths only in local notes or user-facing replies.
- xcode-27 runners can sit in queue for several minutes; after the icon fix, dispatch the same workflow once and wait rather than editing YAML repeatedly.

### Hypotheses for post-launch calibration

- USD 2.99 premium demand for a Slant/Gokigen diagonal logic puzzle and listing conversion from the first live-gameplay iPhone frame.
- Retention value of 90 campaign bays across six chapters, 366 daily bays, eight unlockable press notes and the hint/undo experience.
- No demand, conversion, retention or rating claim is made before launch; calibrate these hypotheses only with real App Store Connect impressions, product page views, conversion, downloads, sessions, crash and ratings/refunds data.

### Book 17 M0-M3 iteration checklist and acceptance gates

1. M0: choose a puzzle family not used in Books 01-16; document rejected alternatives and a new fictional setting; read this retrospective before coding; define a single-source data schema and uniqueness contract before UI work.
2. M1: at least 30,000 rule assertions with 0 failures; independent verifier checks all campaign and 366 daily puzzles; any in-house solver uniqueness metric is cross-checked against brute force; deterministic seeds recorded.
3. M1 UI: all buttons at least 44 logical pixels inside viewport and pairwise non-overlapping; full pointer playthrough solves every campaign puzzle at par with 0 failures; conflict and failure states are explicitly asserted.
4. M2 visuals: 14 hash-unique store frames (8 iPhone 6.9-inch, 6 iPad 13-inch), first frame live gameplay with HUD; 42 deterministic captures across std/tall/wide tiers inspected; after any re-shoot, regenerate contact sheets, store frames and web shots before approval.
5. M2 web/docs: 3 static English pages, 12 gallery shots, facts generated from source, shared quality gate fails=0 warns=0, PAGES PASS including ASCII guard on pages/docs/scripts.
6. M3 repo preflight: every CI-invoked tool lives inside app from commit 1; assert project.godot sets application/config/icon to an existing 1024x1024 icon before first archive; remote CI success and artifact verified; final docs push keeps root/privacy/support at HTTP 200.
7. M3 recording: scripted review-lab run succeeds; blackdetect trim, dimensions, duration, frame count and MD5 recorded; contact sheet inspected; ASC attachment COMPLETE; notes 3,500-3,999 ASCII chars with all seven Guideline 2.1 answers, no pending text, demoAccountRequired false.
8. M3 archive: workflow pins xcode-27 with Xcode>=27/iOS 27 SDK guard and Godot 4.8; archive-export-verify-upload succeeds; Build VALID, minOs 16.0, usesNonExemptEncryption false; bind to version 1.0.
9. M3 ASC: readback 14/14 screenshots COMPLETE, price, categories, age, rights/copyright, Data Not Collected published, 174/175 territories on with only CHN off, notes and attachment; submit via reviewSubmissions; read back submission, appStoreState and appVersionState WAITING_FOR_REVIEW; freeze binary and metadata.
10. Release aftermath: READY_FOR_SALE triggers user notification with https://apps.apple.com/app/id<APP_ID>, Windows local backup zip plus extracted tree to the game folder under the existing iOS backup root excluding .git/.godot/build caches/secrets/tokens, update backup manifest and checksum JSON, then calibrate the retrospective with real App Store Connect data only.
