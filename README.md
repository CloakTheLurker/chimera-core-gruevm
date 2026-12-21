# GrueVM

A Glk-only core for [Chimera](https://github.com/ToolAssisted-run/chimera),
the frontend for tool-assisted speedruns. GrueVM is a fork of the ScummVM
Chimera core: it builds only ScummVM's **Glk** engine, retaining its
interactive-fiction/text-adventure sub-engines, and drops the other ScummVM
engines, the test engines, OpenGL/Mesa and the unused music/firmware code.
It produces `gruevm.chimeraCore` for Chimera's `cores` folder.

GrueVM has its own core name and system id (`GrueVM`) so it can coexist with
the general ScummVM core.

## Status (2026-12-21, first milestone)

- Based on ToolAssisted-run/chimera-core-scummvm at `854eb283` and ScummVM
  at `a60993f5` (2026-11-03).
- The build contains only the `glk` ScummVM engine: ADRIFT, AdvSys, AGT,
  Alan 2, Alan 3, Archetype, Comprehend, Glulx, Hugo, JACL, Level 9,
  Magnetic Scrolls, Quest, Scott Adams, TADS and Z-code. Other engines and
  non-Glk detection tables are not linked.
- Z-code and Glulx games start and accept typed input in native and
  sandboxed builds; the first Glk-only gate passes (16 checks, including
  savestates, turbo, virtual time and clock start).
- TADS 2 release gating is opened and testing/unsupported Glk games are
  allowed with a log warning instead of a modal dialog. TADS 2 is still
  being made playable and **TADS 3 implementation is the next milestone**:
  until it lands, `.t3` games are not supported.
- The published package is about 54 MB (the previous all-engine core was
  about 121 MB); `core.wbx` is about 90 MB. Mesa, OpenGL, the MT-32/AdLib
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
libmad, each under its own licence; every licence text travels with the
package. See [LICENSE](LICENSE).
