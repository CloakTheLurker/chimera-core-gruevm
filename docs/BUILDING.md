# Building and testing GrueVM

## Requirements

- Linux on x86-64, with GCC (the guest kit's compiler is the system's, over
  miniBox's sysroot), make, Python 3, git, binutils, curl, GNU zip/unzip.
- A Chimera checkout beside this one, with miniBox built: its host library
  and C guest toolchain (`meson-linux`), and its C++ toolchain
  (`meson-cpp`), whose build of musl's math the native reference links:

      mb=<chimera>/extern/chimera-common-minibox
      meson setup "$mb/build/meson-linux" "$mb" && meson compile -C "$mb/build/meson-linux"
      meson setup "$mb/build/meson-cpp" "$mb" -Dguest_cpp=true && meson compile -C "$mb/build/meson-cpp"

- For the frontend test: Chimera built (its `chimera-run` and its window,
  built by `<chimera>/tools/ci-chimera.sh`). The window runs headless.
- No Mesa is needed. About 1-2 GB for the two builds and a few minutes on
  four cores.

## Sources

    git clone --recursive https://github.com/CloakTheLurker/chimera-core-gruevm

- `extern/scummvm` is the pinned ScummVM submodule. `patches/` has:
  `0001-chimera-no-launcher.patch`;
  `0002-glk-keep-subengines-and-allow-unsupported.patch` (keeps TADS in
  release detection/instantiation, fixes the TADS `*engine` assignment and
  accepts testing/unstable Glk games with a log warning instead of a modal);
  `0003-tads2-runtime-setup.patch` (TADS 2 runtime built-in functions and
  vocabulary setup); `0004-tads3-runtime.patch` (TADS 3 engine wiring,
  TADS 3 OS hooks and the `osfacc` fix);
  `0005-glk-subengine-game-fixes.patch` (Quest, AGT, JACL and Scott Adams
  fixes found while adding the sub-engine game matrix); and
  `0006-tads-saves-and-resources.patch` (TADS 2/3 saves and save dialogs,
  the TADS 3 menu save/load path, the memory-backed TADS file layer,
  filename/extension and charset resource fixes, and the Glk line-input
  hook used to replay a menu load through the game's own restore action).
- `thirdparty/tads3/` is the vendored Gargoyle TADS 2/3 runner source used
  by TADS 3, with its licence files; `waterbox/tads3.mk` builds it beside
  ScummVM. It needs no separate download.
- The libraries are pinned by SHA-256 in `waterbox/deps.lock` and fetched by
  `waterbox/fetch-deps.sh`: zlib, libpng, libjpeg-turbo, FreeType, FriBidi
  and libmad. Mesa and the unused audio/video libraries are not fetched.
- ScummVM is configured with `--disable-all-engines --enable-engine=glk`,
  `--disable-detection-full`, `--opengl-mode=none`, release mode and only
  the retained `--with-*` prefixes. `waterbox/scummvm.mk` asserts Glk and
  its features after configure and fails if they are missing.

## The steps

From the repository root, with `MB=<chimera>/extern/chimera-common-minibox`:

    tests/fetch-interactive-fiction.sh <games folder>
    make -C waterbox -f native.mk -j4 MB=$MB     # build/native/run-native, run-wbx
    make -C waterbox -f guest.mk -j4 MB=$MB      # build/guest/core.wbx
    waterbox/build-package.sh -m $MB             # build/package/gruevm.chimeraCore

`native.mk` builds the libraries, ScummVM and the core for the computer;
`guest.mk` builds the same for miniBox (check-wbx checks the image) and
produces `core.wbx`. `build-package.sh` makes the single release package,
`gruevm.chimeraCore`.

## The tests

- `waterbox/run-gate.sh -m <mb> -g <games>`: builds both, then tests
  Z-code (Advent), Glulx (Glulxercise), TADS 2 (Ditch Day Drifter), TADS 3
  (The Quest of the Golden Banana and Blighted Isle), and one freeware game
  for every other Glk sub-engine with typed input, native vs sandbox,
  savestates (`--rerecord`, `--session-at`), turbo, stall/clock start,
  refusals, and texts/names. It also checks TADS 2/3 in-game save and
  restore through the Glk save chooser, global-menu save and load,
  save-file formats, the bundled `charmap/cmaplib.t3r` and an external
  `.3r0` resource, plays the Cloak of Darkness ports through their winning
  walkthroughs, checks line editing (Backspace/Delete/arrows), Shift
  punctuation, CapsLock, mouse click-drag selection and wheel scrolling,
  and checks that the graphical Comprehend story (Transylvania) draws
  coloured picture and bright text/font pixels. Without `-g` the game
  tests say SKIP. Set `CHIMERA_ROOT` for the text-keys check.
- `tests/run-frontend.sh --chimera-root <chimera> -g <games> [--package <file>]`:
  the package through `chimera-run` and through Chimera's window
  (headless); compares the last picture with the native reference, runs
  `--check-turbo-states` and checks the window's bindings.
- `tests/check-release.sh --chimera-root <chimera> --package <file> -g <games>`:
  release identity, a Glk game through `chimera-run`, and Chimera's
  package contract tests.

## Troubleshooting

- `configure did not build the Glk engine` or a missing `USE_*` feature:
  read `build/<flavor>/scummvm/config.log`; something changed in
  `waterbox/scummvm.mk` or the deps libraries.
- `the series does not apply ...`: reset the submodule and reapply:
  `git -C extern/scummvm reset --hard && git -C extern/scummvm clean -fd &&
  waterbox/apply-patches.sh`.
- The guest link fails on `__memcpy_chk`: the guest build configured as a
  native build; ensure `guest.mk` passes `--host=x86_64-linux-musl`.
- A change to the core's C++ is compiled by ScummVM's own make; the link
  follows `build/<build>/scummvm/link.stamp`.
