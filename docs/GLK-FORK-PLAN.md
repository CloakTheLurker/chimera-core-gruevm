# GrueVM fork plan: Glk-only ScummVM core

Status: work started 2026-12-21. The fork is named **GrueVM**, with a
distinct core/package identity from upstream ScummVM. This replaces the
earlier all-engine fork plan. Milestone 1 (Glk-only build, package identity,
release gating, trimmed backend/deps/settings, Glk gate), milestone 2
(TADS 2 repair, TADS 3 runtime, four-game gate), milestone 3 (all 16 Glk
sub-engines with free games and Cloak of Darkness walkthroughs),
milestone 4 (line editing, Shift/CapsLock punctuation, mouse selection and
wheel, and graphical picture/font coverage) and milestone 5 (TADS 2/3
saves and dialogs, the TADS 3 character map and external resources, and
the larger TADS 3 story Blighted Isle) are complete and tested.

## Goal

Fork `ToolAssisted-run/chimera-core-scummvm` into a Glk-only core:

- Build only ScummVM's `glk` top-level engine, with all 16 Glk
  text-adventure sub-engines retained, including a real TADS 3 runtime.
- Drop every other ScummVM engine, both test engines (`testbed` and
  `playground3d`), the 3D/OpenGL path, Mesa, unused libraries, unused
  settings, and the MT-32/CM-32L firmware from the shipped core.
- Keep the core's existing deterministic Chimera machine, keyboard/mouse
  input, virtual clock, savestates and save-data mechanisms for Glk.
- Decisions taken by the owner on 2026-12-21: name **GrueVM** (distinct from
  upstream), keep libmad/MP3 sound, keep all 26 translations, implement
  TADS 3, and allow unsupported/testing Glk games with a log warning.
- Produce a smaller, self-contained text-adventure core that can be built
  and tested on its own. Do not assume the package is under GitHub's 100 MB
  file limit until it is measured.

## Cloned baseline and what is already there

- Fork point: `ToolAssisted-run/chimera-core-scummvm`, branch `main`,
  commit `854eb283` (2026-12-17), cloned in
  `/home/cloak/Projects/chimera-dev/chimera-core-scummvm`.
- ScummVM submodule: `a60993f5eeac0e0450c9d6f218af3667b0db75c9`
  (2026-11-03), shallow in `extern/scummvm`.
- The published `nightly-2026-12-17` package was inspected: its `core.wbx`
  contains `GlkMetaEngine`, `Glk AGiliTy`, `Glk version` and other Glk
  strings. Glk is already compiled by default in upstream.
- Upstream `waterbox/scummvm.mk` currently builds all default engines plus
  testbed/playground3d, links Mesa/OpenGL, and carries the MT-32 settings
  and firmware declarations. The fork removes that surrounding weight while
  keeping the Glk module and its sub-engines.

The 16 Glk sub-engines under `extern/scummvm/engines/glk/` are:

ADRIFT, AdvSys, AGT, Alan 2, Alan 3, Archetype, Comprehend, Glulx, Hugo,
JACL, Level 9, Magnetic Scrolls, Quest, Scott Adams, TADS and Z-code.

The upstream limits at the fork point were:

- TADS 2 is implemented (`engines/glk/tads/tads2/`), but release builds
  omitted it through `#ifndef RELEASE_BUILD` guards (fixed by patch 0002;
  its empty runtime stubs are fixed by patch 0003).
- TADS 3 was only a stub: `engines/glk/tads/tads3/tads3.cpp` had an empty
  `runGame()` with `// TODO`. The owner chose to implement TADS 3 rather
  than refuse it; `thirdparty/tads3/` and patch 0004 now run it.
- TADS `readSaveData` / `writeGameData` in `engines/glk/tads/tads.cpp` are
  TODOs. Chimera's savestates copy full guest memory, so they may still work,
  but in-engine save data needs testing.
- The core's keyboard mapping is US-layout (`chimera-machine.cpp`,
  `keyAscii`); Glk line input reads the generated `Common::KeyState.ascii`
  for ordinary characters and uses keycodes for special keys.

## TADS 3 implementation decision

TADS 3 must run real `.t3` games, not just detect and refuse them. The
public TADS 3 runtime from tads.org is copyrighted freeware whose licence
restricts modification and commercial distribution. Gargoyle carries a
port of the TADS 2/3 runner with permission from the author under
GPL-2.0-or-later (the `garglk/terps/tads` sources and their `glk` adapter).
Use that GPL-compatible runner as the starting point, keep its copyright
and licence files, and make the port-specific changes in a clean adapter:

1. Vendor the TADS 3 runtime sources (and the TADS 2/3 Glk adapter) with
   their licence files. Decide whether they live under a top-level
   `thirdparty/tads3/` directory or are added by a numbered patch to the
   pinned submodule; keep them out of the core's own MIT code.
2. Implement the Glk C shim against `Glk::GlkAPI`: the TADS runner calls
   standard `glk_*` functions, while ScummVM's Glk engine exposes methods
   on the `Glk` engine (`g_vm->glk_*`). Provide the subset of Glk functions
   and types TADS 3 uses, plus the Gargoyle-compatible extensions it
   expects (`garglk_*` where needed), without changing ScummVM's Glk core.
3. Port the OS/stdio layer used by TADS 3 (`osportable`, `osglk`, TADS 2
   `osifc`) to ScummVM's `Common::File`, `Common::DumpFile`, save manager,
   `OSystem` clock and Glk streams, so no raw libc filesystem/process calls
   happen in the sandbox. The existing ScummVM TADS 2 adapter
   (`engines/glk/tads/os_glk.cpp` and `tads2/`) is the reference for
   ScummVM Glk calls and file handling; extend it or share a common adapter.
4. Wire `Glk::TADS::TADS3::runGame()` to load the detected game file,
   initialize the T3 VM (`vm_run_image_main` / `CVmMainClientConsole`
   equivalent), run it on ScummVM's coroutine stack, and handle quit,
   errors, Glk events, timers, sound and screen updates deterministically.
   Implement `readSaveData` / `writeGameData` or document/refuse Quetzal
   chunks only after testing Chimera savestates; keep TADS 3 memory in the
   normal guest heap so Chimera snapshots capture it.
5. Handle TADS 3's external resources (`.t3r`/`.t3` image resources):
   include any required charmap/resource data in the core's engine-data
   archive or read it from the game zip through ScummVM's `Common::File`;
   do not rely on host paths. Keep the TADS 2 and TADS 3 interpreters
   selectable from the existing TADS detection table.
6. Add a freely redistributable TADS 3 test story (or author a minimal one
   with the TADS 3 compiler) to the fetched test set, exercise typing,
   clock, savestates/turbo and release startup, and record the game's
   licence/SHA-1. Test TADS 2 separately with Ditch Day Drifter or another
   freeware TADS 2 story.

TADS 3 is a large integration, not a small patch; keep it a distinct
milestone in `docs/PLAN.md` and do not publish GrueVM as having TADS 3
support until that milestone's gate passes.

Outcome (2026-12-21): implemented with Gargoyle's runner under
`thirdparty/tads3/` and `patches/0004-tads3-runtime.patch`, bridged to
ScummVM's Glk/OS layer by `waterbox/tads3_bridge.cpp` and
`engines/glk/tads/os_tads3.cpp`. The gate starts both Ditch Day Drifter
(TADS 2) and The Quest of the Golden Banana (TADS 3), types into them and
compares native and sandbox; see the milestone 2 entry in `docs/PLAN.md`.

## Required Glk release fixes (still in scope)

These are independent of engine pruning and must be fixed in this fork:

1. **Restore TADS 2 in release packages.**
   `waterbox/scummvm.mk` passes `--enable-release`, which defines
   `RELEASE_BUILD`. At this pin, `engines/glk/detection.cpp` guards TADS
   includes, game lists, `findGame`, `detectGames`, `detectClashes` and
   detection-entry enumeration with `#ifndef RELEASE_BUILD` (around lines
   51, 151-152, 182-183, 265-287, 310-311 and 348-349).
   `engines/glk/metaengine.cpp` does the same around
   `createInstance` (around lines 57, 146 and 172-181). A TADS 2 game is
   therefore not detected or started by a normal release build.

2. **Do not let supported Glk games block on the unsupported-game modal.**
   Glulx entries are marked `kTestingGame` (`engines/glk/glulx/detection.cpp`,
   with four IDs `kUnstableGame`); Comprehend entries are testing/unstable,
   ADRIFT 5 is unstable, and a few Z-code entries are unstable.
   `GlkMetaEngine::createInstance` calls `isGameAllowed`, which in a
   release build calls `Engine::warnUserAboutUnsupportedGame()`. That opens
   `GUI::MessageDialog` (`engines/engine.cpp:869-889`) and waits for a
   click. `enable_unsupported_game_warning` defaults to true
   (`base/commandLine.cpp:346`). Chimera feeds no input during Init, so a
   Glulx game can stall out the Init frame budget instead of starting.
   Owner decision: accept unsupported/testing Glk games and log a warning
   instead of showing a modal. Patch `isGameAllowed` (or the equivalent
   core path) to return true and emit a log warning; never open a dialog
   during Init.

3. **TADS 3 is a supported milestone, not a refusal.** Keep its detection
   entries and route them to the new TADS 3 runtime once the integration
   above lands; do not leave them pointing at the empty stub in a release
   package.

4. **Optional ADRIFT table entries.** Some ADRIFT 4/5 detection entries are
   inside `#ifndef RELEASE_BUILD` in
   `engines/glk/adrift/detection_tables.h` (around line 1835). Include them
   only if the fork also intends to expose unsupported games; test the
   resulting behavior.

## What changes for a Glk-only build

### 1. ScummVM configure and engine selection

In `waterbox/scummvm.mk`:

- Replace the default/test-engine selection with:
  - `--disable-all-engines --enable-engine=glk` for every build.
  - The order matters: configure's `engine_disable_all` runs for
    `--disable-all-engines`, then `engine_enable` handles `--enable-engine=glk`.
    Verify `configure.out` lists only `glk` and `config.mk` has
    `ENABLE_GLK = STATIC`.
- Add `--disable-detection-full`. Upstream defaults
  `_detection_features_full=yes` (`configure`, `DETECTION_FULL`), so
  `Makefile.common` includes all engines' module files and links every
  engine's detection objects even when those engines are disabled. For a
  Glk-only core, disable it so only Glk detection is built. Consequence:
  non-Glk games stop being identified as known unsupported games and fail
  with ScummVM's no-game error instead of "Could not find suitable engine
  plugin". Update the tests and docs for that new refusal text.
- Remove the `TEST_ENGINES` branches and the `testbed` /
  `playground3d` `--enable-engine` / `--disable-engine` logic. There is no
  test package built from test engines.
- Keep the Glk dependency features enabled and assert them after configure:
  `16bit`, `freetype2`, `jpeg`, `png`, and the `unp64` component. Glk's
  `configure.engine` declares those dependencies; `unp64` is ScummVM's
  internal `common/compression/unp64/` source, not an external tarball.
- Add an explicit build assertion that the generated object/data lists
  contain the Glk engine objects, all intended Glk sub-engine objects, and
  `fonts.dat` in the engine-data list. This catches a future configure or
  patch regression that silently removes Glk.
- Drop the OpenGL configure request: remove `--opengl-mode=gl` (use
  `--opengl-mode=none` or omit it), and remove `patches/0002` because the
  null backend no longer needs a private OpenGL path.

### 2. Backend and declarations

- Delete or stop building `waterbox/backend/chimera-gl.cpp` and
  `chimera-gl.h`; remove them from `CORE_SRCS` in
  `waterbox/scummvm-objs.mk`.
- In `waterbox/backend/chimera-graphics.cpp` and `chimera-graphics.h`:
  - Remove `_pending3d`, `_render3d`, all `chimeraGl*` calls,
    `kFeatureShadersForGame`, `kFeatureOpenGLForGame`, the 3D readback
    path, and 3D-only format handling.
  - Keep the 2D screen, overlay (ScummVM menus/dialogs), cursor,
    palette and aspect-ratio behavior Glk uses.
  - Keep `setGraphicsMode` accepting 2D transactions if the backend
    interface needs it.
- In `waterbox/backend/chimera-machine.cpp`:
  - Remove `chimeraGlSetOffered`, `chimeraGlProcAddress` / GL feature
    hooks, `renderer` setting handling, the `args[3]` renderer argument,
    and the `musicDriver` / `oplEmulator` / `subtitles` arguments.
  - Remove `g_roms`, `ChimeraRomArchive`, the MT-32/CM-32L ROM lookup and
    firmware handling. Glk has no MT-32 or AdLib requirement.
  - Keep `--path=/game --auto-detect`, the deterministic clock, input
    conversion, mixer, game data archive and save manager.
- In `waterbox/gen-config.py`:
  - Keep all keyboard, mouse, wheel and axis controls and their default
    bindings.
  - Remove `musicDriver`, `oplEmulator`, `subtitles`, `renderer` and the
    four MT-32/CM-32L firmware entries, together with their text keys and
    descriptions. Glk uses its own internal PC speaker and sound streams,
    not ScummVM's AdLib/MT-32 device selection.
  - Decide whether to expose any Glk-specific settings later; do not keep
    dead ScummVM settings just because upstream has them.
  - Regenerate `waterbox.config`, `default_keybinds.json`,
    `backend/controls.h`, `input-names.h` and `languages/en.json` from the
    script.
  - Prune stale keys from the other language tables and run
    `write-languages.py`, `tests/check-names.py`, Chimera's
    `check-core-texts.py`, and update `README.md` for the removed settings
    and firmware.
- If the core package uses its own name/systemId (recommended for a
  Glk-only fork so it can coexist with upstream ScummVM), change the
  identity in `gen-config.py` and all packaging/tests that refer to
  `scummvm.chimeraCore` or `ScummVM`. If it is meant as a drop-in
  replacement, keep the identity and state clearly in the README that
  non-Glk ScummVM games are no longer playable.

### 3. Libraries, Mesa and licenses

Keep only what Glk and ScummVM's common runtime need:

- Keep: zlib, libpng, libjpeg-turbo, FreeType, and the internal `unp64`
  component. These are Glk's declared dependencies and required by its
  bitmap/picture/font paths.
- Keep `libmad` and MP3 sound in Glk (`engines/glk/sound.cpp` under
  `#ifdef USE_MAD`): owner decision 2026-12-21.
- Keep FriBidi and all 26 translations: owner decision 2026-12-21.
- Drop: libogg, libvorbis, libFLAC, FAAD2, libtheora, libmpeg2, giflib,
  Mesa, and the MT-32 emulator (unless a later measured need appears).
- Update `waterbox/scummvm.mk` with explicit disables for dropped
  configure features (`--disable-ogg`, `--disable-vorbis`,
  `--disable-flac`, `--disable-faad`, `--disable-mpeg2`,
  `--disable-theoradec`, `--disable-gif`, `--disable-mt32emu`). Keep the
  `--with-mad-prefix` and `--with-fribidi-prefix` entries and the other
  retained `--with-*` prefixes; remove the prefixes of dropped libraries.
- Update `waterbox/deps.lock`, `waterbox/deps.mk`, `waterbox/fetch-deps.sh`
  behavior/tests and `waterbox/deps-config/` to remove unused releases and
  configs. Update the CI dependencies cache keys and any test that checks
  all pinned tarballs; `fetch-deps.sh` will fetch fewer archives.
- In `waterbox/core.mk`, `waterbox/native.mk` and `waterbox/guest.mk`:
  remove `MESA_*` variables, `MESA_CHECK` and `MESA_LINK` from the
  native and guest links. Remove `waterbox/setup-mesa.sh` from build docs
  and CI. The guest link's pthread/TLS flags were needed for Mesa; after
  removal, verify linking and `check-wbx.sh` still pass and remove only
  flags that are truly unused. Check whether `wbx-tp-rewrite.py` is still
  needed; keep it if the guest image still has thread-pointer sites.
- Update `waterbox/licenses/`, `waterbox/package-licenses.json` and the
  root `LICENSE`/README: remove licences for dropped libraries/Mesa and
  keep the GPL-3.0-or-later terms for ScummVM and the retained libraries
  and fonts. Verify `package-licenses.py` succeeds with the shorter list.
- Do not delete disabled ScummVM engine source from the pinned submodule;
  the fork keeps upstream's source tree and applies patches/build flags.
  The package, not the checkout, is the smaller artifact.

### 4. Test suite: replace testbed/3D coverage with Glk coverage

The upstream tests are built around ScummVM's test engines and freeware
point-and-click games. With only Glk enabled, those cannot run. Plan for a
single package (published and tested from one Glk-only build) instead of
the current release/test-package split:

- Remove the `TEST_ENGINES`, `build/guest-release` and
  `build/package-tests` split; simplify `waterbox/build-package.sh`,
  `waterbox/guest.mk`, `waterbox/native.mk`, and `waterbox/scummvm.mk`.
  Keep `build.json` variant `release` and the contract tests.
- Remove or retire `tests/make-testbed.py`, `tests/make-playground3d.py`,
  the testbed/3D sections of `waterbox/run-gate.sh`,
  `tests/run-frontend.sh` and `tests/check-release.sh`, and the
  freeware point-and-click fetch entries.
- Add `tests/fetch-interactive-fiction.sh` (or equivalent) with explicit
  source URL, SHA-1 and licence record for every test game. Do not commit
  game files. Candidate content:
  - Z-code and/or Glulx: a tiny Inform 6 test story authored by this
    project under the repository's licence, compiled during the fetch/test
    setup with `inform6` (add the compiler to CI and docs); or a
    public-domain source such as Glulxercise (its source header says it is
    public domain), compiled with `inform6 -G` for Glulx.
  - TADS 2: a freely redistributable TADS 2 game such as Ditch Day Drifter
    (freeware; verify the exact archive, its licence text allowing free
    unmodified distribution, and pin its SHA-1 in the fetch script). This
    is needed to prove the release-gating patch works.
  - Optional: one graphical Glk game/bitmap story to test image windows
    and picture decoding.
- Rewrite `waterbox/run-gate.sh` tests around Glk:
  - `glk:engines`: release build lists `glk` and all 16 sub-engines, with
    TADS 2 enabled; assert non-Glk engines and their detection objects are
    absent from `objs.txt`/`configure.out`.
  - `glk:zcode` and `glk:glulx`: start a game, type a command
    (`KeyL`, `KeyO`, `KeyO`, `KeyK`, `KeyReturn`, etc.) through the input
    harness and compare native = sandbox and the picture after input with
    the picture before input.
  - `glk:tads2`: start Ditch Day Drifter (or equivalent) in the release
    package, proving TADS 2 is no longer omitted.
  - `glk:input`: cover Shift/CapsLock punctuation, Backspace, Delete,
    arrows, Enter and mouse clicks; keep a native = sandbox comparison.
  - `glk:clock`: clock-start and virtual-time tests using Glk timers and
    `getTimeAndDate`.
  - `glk:states`: `--rerecord`, `--session-at`, `--turbo` and Chimera's
    `--check-turbo-states` on the Glk story.
  - `glk:saves`: Export Save Data / Save data slot through Glk
    `Streams`/Quetzal if the chosen game exercises it; otherwise record
    the limitation instead of claiming save-data support.
  - `glk:graphics`: only if a graphical Glk test game is added.
  - Keep shared tests that still apply: refusals (no game, not a zip,
    unknown game), texts/names, contract tests.
- Rewrite `tests/run-frontend.sh`:
  - Build one Glk-only package and create a Glk project/movie with
    `tests/make-project.py`; check `chimera-run` and Chimera's window
    against the native reference at the last frame.
  - Keep the turbo-states check and binding checks using the Glk project.
  - Remove the testbed and Playground 3D branches and `-3d` references.
- Rewrite `tests/check-release.sh`:
  - Assert the package says release.
  - A non-Glk game/sample is refused with the new no-game reason (no
    longer the old "Could not find suitable engine plugin" expectation).
  - A Glk game (for example the TADS 2 story and the Z-code/Glulx story)
    runs through `chimera-run` and ends on the native reference picture.
  - Run Chimera's contract tests against the same package.
- Update `.github/workflows/chimera.yml`:
  - Remove Mesa setup/cache/build steps and 3D/test-engine-related steps
    and package builds.
  - Fetch the Glk test content instead of freeware point-and-click games.
  - Add the new `glk:*` names to the explicit gate-name check list.
  - Test the published package directly; no separate test-package contract
    test step if there is only one package.
- For every new check, break it once on purpose and see it fail, as
  `AGENTS.md` requires; record the failure and pass counts.

### 5. Raw libc and sandbox audit

Audit Glk code for calls that bypass the core's filesystem/save layer:
JACL's `jpp.cpp` (`fopen`), JACL `interpreter.cpp` (`rename`), Level 9 and
Magnetic debug logging `fopen` paths, and ADRIFT/Alan `system()` helper
calls. Determine which are reachable in normal play; route reachable file
operations through `Common::File`/`DumpFile`/the save manager, or keep them
behind disabled debug/test paths. Add a Glk patch only for reachable cases.

Also check:
- `fonts.dat` is still present in the engine-data zip and loaded from
  memory (`Screen::loadFonts`); assert it in the build.
- Glk's `Streams::createByPrompt` uses ScummVM's `SaveLoadChooser` for
  in-game save/load dialogs. Decide whether to support those through the
  core's mouse/keyboard or document them as not needed for Chimera
  snapshots; do not claim save-data integration without a test.
- `Glk` GUI menus (Ctrl+F5) still use the overlay/cursor path; verify
  they draw and accept input with 3D removed.
- Graphical Glk windows use JPEG/PNG/FreeType only; verify one graphical
  story if added, and ensure no required `USE_*` dependency was dropped.

### 6. Package, docs and publish decisions

- Update `README.md` to say this is a Glk-only ScummVM core (not a
  general ScummVM replacement if a distinct identity is chosen), list the
  retained sub-engines and known limits (US keyboard, possible in-game
  save dialog limits), and remove all non-Glk engine and MT-32/3D claims.
- Update `docs/PLAN.md` with dated entries for the fork, measurements and
  each correction; update `docs/BUILDING.md` for fewer dependencies,
  no Mesa, no test package, new test fetches and commands. Update
  `AGENTS.md` commands/layout and the license note.
- Decide package identity and publication:
  - A distinct fork id/system name (recommended if installed beside the
    official ScummVM core) requires changing `gen-config.py`,
    `build-package.sh`, `tests/check-release.sh`, CI artifact/roster paths
    and all `scummvm.chimeraCore` references.
  - A drop-in `scummvm.chimeraCore` keeps compatibility paths but replaces
    upstream and loses all non-Glk games.
  - Point `.github/workflows/chimera.yml`'s publish job at the chosen
    repository/artifact, or disable publishing until the owner decides.

## Validation and acceptance

The fork is done when:

1. `configure` output and `config.mk` show only `glk` (and its 16
   sub-engines); no other ScummVM engine or detection objects are linked.
2. The release package starts Z-code, Glulx, TADS 2 and TADS 3 test games
   with no modal warning.
3. Native and sandbox runs are identical for the Glk sample movies,
   including typed input, timers, savestates, turbo seek and (if
   implemented) save data.
4. TADS 2, TADS 3 and the Glk release-gating patches are covered by
   tests that failed before the patch.
5. `fonts.dat` and the retained libraries are present; no Mesa/OpenGL,
   MT-32 ROM requirement, testbed/playground3d, or unused library/setting
   remains in the package.
6. `waterbox/run-gate.sh`, `tests/run-frontend.sh`,
   `tests/check-release.sh`, Chimera's contract tests and the CI workflow
   pass from a cold checkout.
7. Record actual package and `core.wbx` sizes. If the package is still
   above GitHub's 100 MB limit, consider the next measured reductions:
   drop translations/extra GUI themes, disable HQ/edge scalers, drop
   libmad/MP3, reduce `SCVM_MAX_W/MAX_H` capacity to the maximum Glk screen
   in use, or strip further debug strings. Do not make any of these cuts
   without testing Glk first.

## Decisions recorded for GrueVM (2026-12-21)

1. Name/identity: **GrueVM**, distinct from upstream (`coreName` /
   `systemId` `GrueVM`, package `gruevm.chimeraCore`; repository
   `chimera-core-gruevm`).
2. Sound: keep libmad and MP3 support in Glk.
3. Translations: keep FriBidi and all 26 language tables.
4. TADS 3: implement it (Milestone above), not a refusal.
5. Unsupported/testing Glk games: allow them with a log warning, no modal.
6. Publication destination and final attribution note still belong to the
   owner; keep the package local/unpublished until the gates pass.
