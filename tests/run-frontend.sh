#!/bin/bash
# GrueVM's frontend tests: the package through chimera-run and Chimera's
# headless window, playing a Glk game (Advent from
# tests/fetch-interactive-fiction.sh, -g <folder>) with typed input.
#
# usage: tests/run-frontend.sh --chimera-root <chimera> -g <games> [-m <miniBox>] [--package <gruevm.chimeraCore>]
# Needs the native reference built (make -C waterbox -f native.mk).
set -u

here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/.." && pwd)"
wb="$root/waterbox"
chimera_root=""
mb="${MINIBOX_DIR:-}"
games="${SCUMMVM_GAMES:-}"
given_pkg=""
while [ $# -gt 0 ]; do
	case "$1" in
		--chimera-root) chimera_root="$2"; shift ;;
		--package) given_pkg="$2"; shift ;;
		-m) mb="$2"; shift ;;
		-g) games="$2"; shift ;;
		*) echo "unknown option: $1" >&2; exit 2 ;;
	esac
	shift
done
[ -n "$chimera_root" ] && [ -d "$chimera_root" ] || { echo "say where Chimera is: --chimera-root <chimera checkout>" >&2; exit 2; }
chimera_root="$(cd "$chimera_root" && pwd)"
[ -n "$mb" ] || mb="$chimera_root/extern/chimera-common-minibox"
chimera_exe="$chimera_root/build/meson-linux/source/ui/chimera"
crun="$chimera_root/build/dll/chimera-run"
[ -x "$crun" ] || crun="$chimera_root/build/meson-linux/chimera-run"
rn="$root/build/native/run-native"
work="$root/build/frontend"
rm -rf "$work"
mkdir -p "$work/native" "$work/proj"
ok=0; failed=0; skipped=0
report() {
	printf "%-22s %-6s %s\n" "$1" "$2" "$3"
	case "$2" in PASS) ok=$((ok+1)) ;; SKIP) skipped=$((skipped+1)) ;; *) failed=$((failed+1)) ;; esac
}
printf "%-22s %-6s %s\n" "Check" "Result" "Detail"
printf "%-22s %-6s %s\n" "-----" "------" "------"

[ -x "$rn" ] || { echo "the native reference is not built: $rn (make -C waterbox -f native.mk)" >&2; exit 1; }
if [ -z "$games" ] || [ ! -f "$games/advent.zip" ]; then
	echo "needs advent.zip in a game folder (-g <folder>, tests/fetch-interactive-fiction.sh)" >&2
	exit 1
fi
game="$games/advent.zip"
cp "$game" "$work/proj/advent.zip"
cp "$game" "$work/native/game.zip"
printf '{"game":["game.zip"]}' > "$work/native/slots"
printf '{}' > "$work/native/settings"

if [ -n "$given_pkg" ] && mkdir -p "$work/pkg" && cp "$given_pkg" "$work/pkg/gruevm.chimeraCore"; then
	report "package" PASS "given: $given_pkg ($(sha1sum "$given_pkg" | cut -c1-40))"
elif bash "$wb/build-package.sh" -m "$mb" -o "$work/pkg" > "$work/package.log" 2>&1; then
	report "package" PASS "$(grep 'package sha1' "$work/package.log")"
else
	report "package" FAIL "see build/frontend/package.log"; echo; echo "$ok ok, $failed failed"; exit 1
fi
pkg="$work/pkg/gruevm.chimeraCore"

frames=180
press=(--press 30:KeyL:1 --press 32:KeyO:1 --press 34:KeyO:1 --press 36:KeyK:1 --press 38:KeyEnter:1)
"$rn" "$work/native" --frames "$frames" "${press[@]}" \
	--screenshot "$((frames - 1)):$work/native.last.tga" > "$work/native.txt" 2> "$work/native.err"
python3 "$here/make-project.py" "$pkg" "$work/proj/test.chimeraProject" "$frames" \
	"press=Key L:30:1" "press=Key O:32:1" "press=Key O:34:1" "press=Key K:36:1" "press=Key Enter:38:1" \
	-- "game=$work/proj/advent.zip" > /dev/null

if [ ! -x "$crun" ]; then
	report "engine:project" SKIP "no chimera-run at $crun"
else
	( cd "$work" && timeout 900 "$crun" --project "$work/proj/test.chimeraProject" "$pkg" --files "$work/proj" --frames "$frames" \
		--screenshot "$((frames - 1))=$work/proj.last.tga" --meta "$work/proj.meta" > "$work/proj.log" 2>&1 )
	if grep -q '^status=OK' "$work/proj.meta" 2>/dev/null &&
	   python3 "$here/compare-pictures.py" "$work/native.last.tga" "$work/proj.last.tga" > "$work/proj.pic" 2>&1; then
		report "engine:project" PASS "Advent, 180 frames with 'look' typed in a project: the last picture is the native reference's, $(cat "$work/proj.pic")"
	else
		report "engine:project" FAIL "$(grep -m1 '^detail=' "$work/proj.meta" 2>/dev/null) $(cat "$work/proj.pic" 2>/dev/null) (build/frontend/proj.log)"
	fi
	if ( cd "$work" && timeout 900 "$crun" --project "$work/proj/test.chimeraProject" "$pkg" --files "$work/proj" \
		--check-turbo-states 40,80,120 > "$work/turbo.log" 2>&1 ); then
		report "engine:turbo-states" PASS "states stored at frames 40, 80 and 120 of the project are the same bytes drawn or not"
	else
		report "engine:turbo-states" FAIL "$(grep -m1 '^turbo-states frame .*differs' "$work/turbo.log") $(grep -m1 '^turbo-states  ' "$work/turbo.log") (build/frontend/turbo.log)"
	fi
fi

if [ ! -x "$chimera_exe" ]; then
	report "window:project" SKIP "Chimera's window is not built ($chimera_exe)"
	echo; echo "$ok ok, $failed failed, $skipped skipped"; [ "$failed" -eq 0 ]; exit
fi
[ -n "${QT_LIB_DIR:-}" ] && export LD_LIBRARY_PATH="$QT_LIB_DIR${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
export ALSOFT_DRIVERS=null CHIMERA_CORES_DIR="$work/pkg" CHIMERA_QT_CACHE="$work/qt-cache" CHIMERA_QT_RECOVERY="$work/qt-recovery" \
	CHIMERA_QT_HASHES="$work/qt-file-hashes.txt" CHIMERA_QT_CHIMERA_SETTINGS="$work/no-chimera-config.ini"
export MINIBOX_LOG="$work/minibox.log"
config="$work/settings.json"
python3 -c 'import json, sys; json.dump({"paths.base": sys.argv[2]}, open(sys.argv[1], "w"), indent=2)' "$config" "$work"

gui() { # gui <tag> <config> <project> <frames>
	local tag="$1" cfg="$2" project="$3" nframes="$4"
	mkdir -p "$work/$tag"
	printf 'frames=%s\nmeta=%s\nshot=%s\n' "$nframes" "$work/$tag/meta.txt" "$work/$tag/last.png" > "$work/$tag/job.txt"
	( cd "$work" && MINIHAWK_JOB="$work/$tag/job.txt" timeout 900 "$chimera_exe" --headless "--config=$cfg" \
		"--core=$pkg" "--project=$project" "--lua=$here/frontend.lua" ) > "$work/$tag.log" 2>&1
}
meta() { sed -n "s/^$2=//p" "$work/$1/meta.txt" 2>/dev/null; }

gui gui "$config" "$work/proj/test.chimeraProject" "$frames"
if [ "$(meta gui status)" = "OK" ] && python3 "$here/compare-pictures.py" --shown 4:3 "$work/native.last.tga" "$work/gui/last.png" > "$work/gui.pic" 2>&1; then
	report "window:project" PASS "the project opened in Chimera: after $(meta gui frames) frames, $(meta gui width)x$(meta gui height), the picture is the reference's ($(cat "$work/gui.pic"))"
else
	report "window:project" FAIL "status $(meta gui status) $(meta gui detail); $(cat "$work/gui.pic" 2>/dev/null) (build/frontend/gui.log)"
fi

mkdir -p "$work/keys"
printf 'out=%s/keys/controls.json\nmeta=%s/keys/meta.txt\n' "$work" "$work" > "$work/keys/job.txt"
( cd "$work" && MINIHAWK_JOB="$work/keys/job.txt" timeout 900 "$chimera_exe" --headless "--config=$work/settings.keys.json" \
	"--core=$pkg" "--project=$work/proj/test.chimeraProject" "--lua=$here/dump-controls.lua" ) > "$work/keys.log" 2>&1
if grep -q "^status=OK" "$work/keys/meta.txt" 2>/dev/null && python3 "$here/check-keybinds.py" "$work/keys/controls.json" "$wb/default_keybinds.json" "GrueVM" "Mouse Left Button" > "$work/keys.txt" 2>&1; then
	report "window:keybinds" PASS "$(cat "$work/keys.txt")"
else
	report "window:keybinds" FAIL "$(head -1 "$work/keys.txt" 2>/dev/null) (build/frontend/keys.log)"
fi

echo
echo "$ok ok, $failed failed, $skipped skipped"
[ "$failed" -eq 0 ]
