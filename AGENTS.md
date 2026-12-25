# AGENTS.md - GrueVM

GrueVM is a Glk-only Chimera core: a fork of
`ToolAssisted-run/chimera-core-scummvm` that builds only ScummVM's `glk`
engine and its text-adventure sub-engines. Read Chimera's `docs/new-core.md`,
this repository's `docs/GLK-FORK-PLAN.md` and `docs/PLAN.md` first.

## Layout

- `extern/scummvm` - ScummVM at a pinned commit. The build applies
  `patches/` in place (`waterbox/apply-patches.sh`) and never writes
  anything else into it. `patches/0001` is the Chimera launcher hook;
  `patches/0002` keeps the Glk sub-engines in release builds, fixes the TADS
  engine assignment and logs unsupported/testing Glk games instead of
  showing a modal; `patches/0003` supplies the TADS 2 runtime's built-in
  function and vocabulary setup; `patches/0004` wires TADS 3 to the vendored
  runtime, adds its OS hooks and fixes `osfacc`'s return convention;
  `patches/0005` fixes Quest (trim, empty token, exec), AGT's zero-length
  `fread`/`fwrite`, JACL's generic game descriptor and Scott Adams Cloak
  detection; `patches/0006` adds TADS 2/3 save data and dialogs,
  memory-backed TADS file IO, menu save/load through the game's restore
  action, filename/extension and charset resource fixes, and the Glk
  line-input hook.
- `thirdparty/tads3/` - Gargoyle's TADS 2/3 runner source (GPL-2.0-or-later
  by permission of the TADS author), with `COPYING.Gargoyle`,
  `LICENSE.TXT` and the `charmap/` data (`cmaplib.t3r`, the TADS 3
  character map library courtesy of Ilya Goz), vendored for TADS 3.
  `waterbox/tads3.mk`, `tads3_bridge.cpp` and `tads3_compat.h` compile it
  and bridge it to ScummVM; keep its licence files with it.
- `waterbox/scummvm.mk` - configures ScummVM with
  `--disable-all-engines --enable-engine=glk --disable-detection-full`, no
  OpenGL, release mode and only the retained libraries, and asserts the Glk
  engine/features in `config.mk`/`config.h`.
- `waterbox/deps.lock`, `deps.mk`, `fetch-deps.sh`, `deps-config/`,
  `licenses/` - zlib, libpng, libjpeg-turbo, FreeType, FriBidi and libmad.
  Mesa and the video/audio codecs not used by Glk are gone.
- `waterbox/backend/` - the OSystem: `chimera-machine.cpp` (stack, clock,
  timers, sound, input, starting ScummVM), `chimera-graphics.cpp` (2D
  screen, overlay, cursor), `chimera-fs.cpp` (game folder from zip),
  `chimera-saves.cpp` (saved games in memory), `coroutine.c`, `controls.h`.
  There is no `chimera-gl.cpp` and no 3D path.
- `waterbox/gen-config.py` writes `waterbox.config` (core name `GrueVM`,
  `systemId` `GrueVM`), `default_keybinds.json`, `backend/controls.h`,
  `input-names.h` and the English texts. `write-languages.py` writes the
  other 25 language tables; all 26 are kept.
- `waterbox/build-package.sh` makes the one package,
  `build/package/gruevm.chimeraCore`.
- `tests/fetch-interactive-fiction.sh` downloads the test games into a
  folder: Advent (Z-code), Glulxercise (Glulx), Ditch Day Drifter (TADS 2),
  The Quest of the Golden Banana and Blighted Isle (TADS 3), one freeware
  game for every other Glk sub-engine, and Cloak of Darkness ports for
  ADRIFT, Alan 3, Hugo, JACL, Quest, Scott Adams and Z-code. Each source
  carries its licence record and SHA-1.
- `tests/` - `run-gate.sh` (native vs sandbox, savestates, turbo, time,
  refusals, texts), `run-frontend.sh` (Chimera headless / window),
  `check-release.sh` (package checks), `check-names.py`,
  `compare-pictures.py`, `make-project.py`, frontend Lua helpers.
- `docs/GLK-FORK-PLAN.md` - fork plan and owner decisions; `docs/PLAN.md` -
  the design log (upstream history plus GrueVM entries); `docs/BUILDING.md`
  - requirements and commands.

## Commands

    mb=<chimera>/extern/chimera-common-minibox
    tests/fetch-interactive-fiction.sh <games folder>
    make -C waterbox -f native.mk -j4 MB=$mb
    make -C waterbox -f guest.mk -j4 MB=$mb
    CHIMERA_ROOT=<chimera> waterbox/run-gate.sh -m $mb -g <games>
    waterbox/build-package.sh -m $mb [-o <folder>]
    QT_LIB_DIR=<Qt lib> tests/run-frontend.sh --chimera-root <chimera> -g <games>
    tests/check-release.sh --chimera-root <chimera> --package build/package/gruevm.chimeraCore -g <games>

There is no test package: the release package is what the tests play.

## Rules

- Everything the game can observe comes from the core: clock, date, files,
  language. A new call ScummVM makes to the outside is answered by the
  backend the same way in both builds.
- Glk must stay in every build. `scummvm.mk` asserts its engine, data
  (`fonts.dat`) and dependencies; do not weaken those checks.
- TADS 2 and TADS 3 must stay runnable: `patches/0003`/`0004` and
  `thirdparty/tads3` implement them (owner decision); do not turn TADS 3
  into a refusal or drop the vendored runtime's licence files. Keep the
  free-game/Cloak-of-Darkness matrix for all 16 Glk sub-engines in
  `run-gate.sh`; see `docs/GLK-FORK-PLAN.md`.
- Unsupported/testing Glk games are accepted with a log warning, never with
  a blocking modal dialog during Init.
- Keep libmad/MP3 and all 26 translations (owner decisions).
- A new test is broken on purpose once and seen to fail.
- Write in plain language; prose is ASCII. Commits: `type(gruevm): what
  changed`, body with how it was tested, Chimera's trailers.
- Stop a run by its PID, never with `pkill -f`.
