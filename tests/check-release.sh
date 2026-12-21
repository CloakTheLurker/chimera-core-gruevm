#!/bin/bash
# GrueVM's package checks, through Chimera's chimera-run:
#
# - release:variant   it says it is the release build (build.json) and its
#                     version does not end in "tests"
# - release:game      a Glk game from tests/fetch-interactive-fiction.sh
#                     (-g, or SKIP without it), with typed input, in a
#                     project: the last picture is the native reference's
# - release:contract  Chimera's contract tests (test-packages) on its folder
#
# usage: tests/check-release.sh --chimera-root <chimera> --package <gruevm.chimeraCore> [-g <games>]
# Needs the native reference built (make -f waterbox/native.mk).
set -u

here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/.." && pwd)"
chimera_root=""
pkg=""
games="${SCUMMVM_GAMES:-}"
while [ $# -gt 0 ]; do
	case "$1" in
		--chimera-root) chimera_root="$2"; shift ;;
		--package) pkg="$2"; shift ;;
		-g) games="$2"; shift ;;
		*) echo "unknown option: $1" >&2; exit 2 ;;
	esac
	shift
done
[ -n "$chimera_root" ] && [ -d "$chimera_root" ] || { echo "say where Chimera is: --chimera-root <chimera checkout>" >&2; exit 2; }
[ -n "$pkg" ] && [ -f "$pkg" ] || { echo "say which package: --package <gruevm.chimeraCore>" >&2; exit 2; }
chimera_root="$(cd "$chimera_root" && pwd)"
pkg="$(cd "$(dirname "$pkg")" && pwd)/$(basename "$pkg")"
crun="$chimera_root/build/dll/chimera-run"
[ -x "$crun" ] || crun="$chimera_root/build/meson-linux/chimera-run"
contract="$chimera_root/build/meson-linux/source/ui/test-packages"
rn="$root/build/native/run-native"
work="$root/build/release-check"
rm -rf "$work"
mkdir -p "$work"

ok=0; failed=0; skipped=0
report() {
	printf "%-18s %-5s %s\n" "$1" "$2" "$3"
	case "$2" in PASS) ok=$((ok+1)) ;; SKIP) skipped=$((skipped+1)) ;; *) failed=$((failed+1)) ;; esac
}
[ -x "$crun" ] || { echo "no chimera-run at $crun" >&2; exit 2; }

unzip -p "$pkg" build.json > "$work/build.json" 2>/dev/null
unzip -p "$pkg" waterbox.config > "$work/waterbox.config" 2>/dev/null
variant="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("variant",""))' "$work/build.json" 2>/dev/null)"
version="$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1])).get("version",""))' "$work/waterbox.config" 2>/dev/null)"
if [ "$variant" = release ] && [ -n "$version" ] && [ "${version%tests}" = "$version" ]; then
	report "release:variant" PASS "build.json says \"release\"; version $version"
else
	report "release:variant" FAIL "variant '$variant', version '$version'"
fi

if [ -n "$games" ] && [ -f "$games/advent.zip" ]; then
	if [ ! -x "$rn" ]; then
		report "release:game" FAIL "the native reference is not built ($rn)"
	else
		frames=180
		press=(--press 30:KeyL:1 --press 32:KeyO:1 --press 34:KeyO:1 --press 36:KeyK:1 --press 38:KeyEnter:1)
		dir="$work/zcode"
		mkdir -p "$dir/native"
		cp "$games/advent.zip" "$dir/game.zip"
		cp "$games/advent.zip" "$dir/native/game.zip"
		printf '{"game":["game.zip"]}' > "$dir/native/slots"
		printf '{}' > "$dir/native/settings"
		"$rn" "$dir/native" --frames "$frames" "${press[@]}" \
			--screenshot "$((frames - 1)):$dir/native.tga" > "$dir/native.txt" 2> "$dir/native.err"
		python3 "$here/make-project.py" "$pkg" "$dir/p.chimeraProject" "$frames" \
			"press=Key L:30:1" "press=Key O:32:1" "press=Key O:34:1" "press=Key K:36:1" "press=Key Enter:38:1" \
			-- "game=$dir/game.zip" > /dev/null
		( cd "$dir" && timeout 900 "$crun" --project "$dir/p.chimeraProject" "$pkg" --files "$dir" --frames "$frames" \
			--screenshot "$((frames - 1))=$dir/run.tga" --meta "$dir/p.meta" > "$dir/p.log" 2>&1 )
		if grep -q '^status=OK' "$dir/p.meta" 2>/dev/null &&
		   python3 "$here/compare-pictures.py" "$dir/native.tga" "$dir/run.tga" > "$dir/pic.txt" 2>&1; then
			report "release:game" PASS "Advent, 180 frames with 'look' typed in a project: the last picture is the native reference's, $(cat "$dir/pic.txt")"
		else
			report "release:game" FAIL "$(grep -m1 '^detail=' "$dir/p.meta" 2>/dev/null) $(cat "$dir/pic.txt" 2>/dev/null) (build/release-check/zcode)"
		fi
	fi
else
	report "release:game" SKIP "needs advent.zip in a folder given with -g (tests/fetch-interactive-fiction.sh)"
fi

if [ -x "$contract" ]; then
	mkdir -p "$work/cores"
	cp "$pkg" "$work/cores/gruevm.chimeraCore"
	if CHIMERA_CORES_DIR="$work/cores" timeout 1500 "$contract" "$work/cores" > "$work/contract.txt" 2>&1; then
		report "release:contract" PASS "$(grep -c '^PASS' "$work/contract.txt") of Chimera's package checks pass ($(tail -1 "$work/contract.txt"))"
	else
		report "release:contract" FAIL "$(grep -m3 'FAIL' "$work/contract.txt" | tr '\n' ' ')"
	fi
else
	report "release:contract" SKIP "Chimera's test-packages is not built ($contract)"
fi

echo
echo "$ok ok, $failed failed, $skipped skipped"
[ "$failed" -eq 0 ]
