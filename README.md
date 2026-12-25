# GrueVM

A Glk-only core for [Chimera](https://github.com/ToolAssisted-run/chimera),
the frontend for tool-assisted speedruns. GrueVM is a fork of the ScummVM
Chimera core: it builds only ScummVM's **Glk** engine, retaining its
interactive-fiction/text-adventure sub-engines, and drops the other ScummVM
engines, the test engines, OpenGL/Mesa and the unused music/firmware code.
It produces `gruevm.chimeraCore` for Chimera's `cores` folder.

GrueVM has its own core name and system id (`GrueVM`) so it can coexist with
the general ScummVM core.

## Status (2026-12-25, fifth milestone)

- Based on ToolAssisted-run/chimera-core-scummvm at `854eb283` and ScummVM
  at `a60993f5` (2026-11-03).
- The build contains only the `glk` ScummVM engine: ADRIFT, AdvSys, AGT,
  Alan 2, Alan 3, Archetype, Comprehend, Glulx, Hugo, JACL, Level 9,
  Magnetic Scrolls, Quest, Scott Adams, TADS and Z-code. Other engines and
  non-Glk detection tables are not linked.
- All 16 Glk sub-engines are exercised in native and sandboxed builds:
  Z-code, Glulx, TADS 2, TADS 3, ADRIFT, AdvSys, AGT, Alan 2, Alan 3,
  Archetype, Comprehend, Hugo, JACL, Level 9, Magnetic Scrolls, Quest and
  Scott Adams. The Glk gate passes 85 checks, including savestates, turbo,
  virtual time, clock start, every freeware game, Cloak of Darkness winning
  walkthroughs for the seven engines that have a port, input/graphics
  coverage (line editing with Backspace, Delete and Left/Right arrows,
  Shift punctuation, CapsLock, mouse click-drag selection and wheel
  scrolling, plus a graphical Glk story (Transylvania) checking coloured
  pictures, image windows and text/font pixels), TADS 2/3 in-game and menu
  saves and restores, the bundled TADS 3 character map and an external
  TADS 3 `.3r0` resource, and the larger TADS 3 story Blighted Isle.
- TADS 2 is repaired by `patches/0003-tads2-runtime-setup.patch` (the
  runtime's built-in function table and vocabulary setup, ported from
  Gargoyle) and runs Ditch Day Drifter. TADS 3 is a real runtime: the
  Gargoyle TADS 2/3 runner is vendored under `thirdparty/tads3/` with its
  licence files and `charmap/cmaplib.t3r`, compiled by `waterbox/tads3.mk`
  and bridged to ScummVM's Glk and OS layer by `waterbox/tads3_bridge.cpp`,
  `waterbox/tads3_compat.h` and `patches/0004-tads3-runtime.patch`; it
  runs The Quest of the Golden Banana and Blighted Isle. TADS 2 and TADS 3
  save and restore work both in-game through the Glk save chooser and
  through the global menu (`readSaveData`/`writeGameData` in
  `patches/0006-tads-saves-and-resources.patch`).
- Tests fetch one freely distributable or freeware game per sub-engine,
  Cloak of Darkness ports (ADRIFT, Alan 3, Hugo, JACL, Quest, Scott Adams
  and the Z-code original), and Blighted Isle (freeware) as the larger
  TADS 3 story, with their licences, sources and SHA-1s recorded in
  `tests/fetch-interactive-fiction.sh`. Patch 0005 fixes the
  Quest property/trim/empty-token/exec bugs, AGT's zero-length `fread`,
  JACL's generic game name and the Scott Adams Cloak detection entry.
- TADS 2 release gating is opened and testing/unsupported Glk games are
  allowed with a log warning instead of a modal dialog.
- The published package is about 55 MB (the previous all-engine core was
  about 121 MB); `core.wbx` is about 93 MB. Mesa, OpenGL, the MT-32/AdLib
  settings and firmware, and the non-Glk libraries are gone.
- Kept by decision: Glk MP3 sound through libmad, all 26 language tables,
  and FriBidi. The core has no user settings yet; the Glk screen and
  keyboard/mouse controls are as before.

## What you bring

The game's folder, as a zip: every file of the game, as ScummVM's Glk
detector would use them from a folder (a zip holding one folder is that
folder). The detector finds the game automatically.

## Buttons and settings

- **The mouse**: its place is two axes, 0 to 65535 across and down the
  screen shown; its three buttons; the wheel, a step a press.
- **The keyboard**: a PC keyboard, each key mapped as ScummVM's SDL 2
  backend does with a US layout. Ctrl+F5 opens ScummVM's menu (save, load,
  options) where Glk uses it.
- No core settings or firmware are declared in this milestone; Glk uses its
  defaults (640x400, its own font selection and colours).

## Building and testing

[docs/BUILDING.md](docs/BUILDING.md) has the commands, tests and package
checks. [docs/PLAN.md](docs/PLAN.md) is the design log, including the new
GrueVM entries. [docs/GLK-FORK-PLAN.md](docs/GLK-FORK-PLAN.md) records the
fork plan and decisions.

## Licence

This repository's own code is MIT; the patches to ScummVM are
GPL-3.0-or-later, as ScummVM is. The built core is distributed under the
GPL-3.0-or-later. It uses zlib, libpng, libjpeg-turbo, FreeType, FriBidi and
libmad, each under its own licence, and vendors Gargoyle's TADS 2/3 runner
under `thirdparty/tads3/` (GPL-2.0-or-later by permission of the TADS
author, with the upstream TADS 3 source licence kept beside it and the
TADS 3 character map library `charmap/cmaplib.t3r` courtesy of Ilya Goz).
Every licence text travels with the package. See [LICENSE](LICENSE).
