#!/bin/bash
# run-gate.sh - GrueVM's tests: the native reference (run-native) and the
# sandbox (core.wbx through run-wbx) are the same machine.
#
# The test games are freely redistributable interactive-fiction games from
# tests/fetch-interactive-fiction.sh: Advent (Z-code), Glulxercise (Glulx),
# Ditch Day Drifter (TADS 2) and The Quest of the Golden Banana (TADS 3).
# Without -g (or SCUMMVM_GAMES) the game tests say SKIP and why.
#
# usage: run-gate.sh -m <miniBox checkout> [-g <game folder>]
set -u
here="$(cd "$(dirname "$0")" && pwd)"
root="$(cd "$here/.." && pwd)"
mb="${MINIBOX_DIR:-}"
games="${SCUMMVM_GAMES:-}"
while getopts "m:g:r:o:" opt; do
	case "$opt" in
		m) mb="$OPTARG" ;;
		g) games="$OPTARG" ;;
		r) ;;
		o) ;;
		*) exit 2 ;;
	esac
done
[ -n "$mb" ] && [ -d "$mb" ] || { echo "pass -m <miniBox checkout>" >&2; exit 2; }
mb="$(cd "$mb" && pwd)"

echo "== build (miniBox $mb)"
mkdir -p "$root/build"
step() { # step <what> <log> <command...>
	local what="$1" log="$2"; shift 2
	if ! "$@" > "$log" 2>&1; then
		grep "error:" "$log" | head -10; tail -15 "$log"; echo "$what failed ($log)"; exit 1
	fi
}
jobs="${JOBS:-4}"
step "the native build" "$root/build/gate-native.log" make -C "$here" -f native.mk -j"$jobs" MB="$mb"
step "the guest build" "$root/build/gate-guest.log" make -C "$here" -f guest.mk -j"$jobs" MB="$mb"
native="$root/build/native/run-native"
wbx="$root/build/native/run-wbx"
core="$root/build/guest/core.wbx"

work="$root/build/gate"
rm -rf "$work"
mkdir -p "$work"
passed=0
fails=0
skips=0
pass() { echo "PASS $*"; passed=$((passed + 1)); }
fail() { echo "FAIL $*"; fails=$((fails + 1)); }
skip() { echo "SKIP $*"; skips=$((skips + 1)); }

# what a run says: the digests (standard output)
digests() { { grep -E '^[A-Za-z]+(\[[^]]*\])?=' "$1"; } || true; }
same() { # same <test> <a.txt> <b.txt> <what>
	digests "$2" > "$2.d"
	digests "$3" > "$3.d"
	if grep -q '^frames=' "$2.d" && cmp -s "$2.d" "$3.d"; then
		pass "$1: $4"
	else
		fail "$1: $4"; diff "$2.d" "$3.d" | head -20
	fi
}
differ() { # differ <test> <a.txt> <b.txt> <what>
	digests "$2" > "$2.d"
	digests "$3" > "$3.d"
	if grep -q '^frames=' "$2.d" && grep -q '^frames=' "$3.d" && ! cmp -s "$2.d" "$3.d"; then
		pass "$1: $4"
	else
		fail "$1: $4 (the runs are the same, or one did not run)"
	fi
}
value() { grep -E "^$2=" "$1" | head -1 | sed "s/^$2=//"; }
mkwork() { # mkwork <dir> <game zip>
	mkdir -p "$work/$1"
	cp "$2" "$work/$1/game.zip"
	printf '{"game":["game.zip"]}' > "$work/$1/slots"
	printf '{}' > "$work/$1/settings"
}
both() { # both <name> <dir> <frames> <options...>: n.txt and w.txt in <dir>
	local name="$1" dir="$2" frames="$3"; shift 3
	"$native" "$work/$dir" --frames "$frames" "$@" > "$work/$name.n.txt" 2> "$work/$name.n.err"
	"$wbx" "$core" "$work/$dir" --frames "$frames" "$@" > "$work/$name.w.txt" 2> "$work/$name.w.err"
}
game_zip() { [ -n "$games" ] && [ -f "$games/$1" ] && echo "$games/$1"; }

type_look=(--press 30:KeyL:1 --press 32:KeyO:1 --press 34:KeyO:1 --press 36:KeyK:1 --press 38:KeyEnter:1)

# ---------------------------------------------------------------- Z-code
if zip="$(game_zip advent.zip)"; then
	echo "== Z-code (Advent)"
	mkwork z "$zip"
	both z z 180 "${type_look[@]}"
	same glk:zcode "$work/z.n.txt" "$work/z.w.txt" "Advent, 180 frames with 'look' typed: native = sandbox"
	"$native" "$work/z" --frames 180 > "$work/z-idle.txt" 2> /dev/null
	differ glk:input:zcode "$work/z-idle.txt" "$work/z.n.txt" "typing reaches the Z-code parser (the run without input is another)"
	"$wbx" "$core" "$work/z" --frames 180 "${type_look[@]}" --rerecord > "$work/z.r.txt" 2> "$work/z.r.err"
	same glk:rerecord "$work/z.r.txt" "$work/z.w.txt" "save+load before every frame = straight ($(sed -n 's/stateBytes=//p' "$work/z.r.err") state bytes)"
	"$wbx" "$core" "$work/z" --frames 180 "${type_look[@]}" --session-at 100 > "$work/z.s.txt" 2> /dev/null
	same glk:session "$work/z.s.txt" "$work/z.w.txt" "saved at frame 100, loaded into a new host = straight"
	"$native" "$work/z" --frames 180 "${type_look[@]}" --turbo > "$work/z.t.txt" 2> /dev/null
	digests "$work/z.t.txt" | grep -v '^videoHash=' > "$work/z.t.d"
	digests "$work/z.n.txt" | grep -v '^videoHash=' > "$work/z.nn.d"
	if cmp -s "$work/z.t.d" "$work/z.nn.d" && [ "$(value "$work/z.t.txt" videoHash)" != "$(value "$work/z.n.txt" videoHash)" ]; then
		pass "glk:turbo: the first half not drawn - the rest is the straight run and its pictures are not there"
	else
		fail "glk:turbo"; diff "$work/z.t.d" "$work/z.nn.d" | head
	fi
	GATE_STALL_US=300000 GATE_STALL_EVERY=50 "$native" "$work/z" --frames 180 "${type_look[@]}" > "$work/z-stall.txt" 2> /dev/null
	same glk:time "$work/z-stall.txt" "$work/z.n.txt" "the computer waiting 0.3 s every 50 frames changes nothing"
	"$native" "$work/z" --frames 180 --clock-start 1893456000 "${type_look[@]}" > "$work/z-2030.txt" 2> /dev/null
	"$wbx" "$core" "$work/z" --frames 180 --clock-start 1893456000 "${type_look[@]}" > "$work/z-2030.w.txt" 2> /dev/null
	same glk:clock "$work/z-2030.txt" "$work/z-2030.w.txt" "the clock starting in 2030: native = sandbox"
else
	skip "glk:zcode: no advent.zip in the game folder (tests/fetch-interactive-fiction.sh <folder>, then -g <folder>)"
fi

# ---------------------------------------------------------------- Glulx
if zip="$(game_zip glulxercise.zip)"; then
	echo "== Glulx (Glulxercise)"
	mkwork g "$zip"
	both g g 180 "${type_look[@]}"
	same glk:glulx "$work/g.n.txt" "$work/g.w.txt" "Glulxercise, 180 frames with 'look' typed: native = sandbox"
	"$native" "$work/g" --frames 180 > "$work/g-idle.txt" 2> /dev/null
	differ glk:input:glulx "$work/g-idle.txt" "$work/g.n.txt" "typing changes the Glulx run"
	if grep -q 'allowing unsupported or testing game' "$work/g.w.err"; then
		pass "glk:warning: the testing game starts with a log warning, not a blocking dialog"
	else
		fail "glk:warning: no log warning in the sandbox error output"
	fi
else
	skip "glk:glulx: no glulxercise.zip in the game folder"
fi


# ---------------------------------------------------------------- TADS
for kind in tads2 tads3; do
	if [ "$kind" = tads2 ]; then zipname=ditchday.zip; label="Ditch Day Drifter (TADS 2)"; fi
	if [ "$kind" = tads3 ]; then zipname=banana.zip; label="The Quest of the Golden Banana (TADS 3)"; fi
	if zip="$(game_zip "$zipname")"; then
		echo "== TADS ($label)"
		mkwork "$kind" "$zip"
		both "$kind" "$kind" 180 "${type_look[@]}"
		same "glk:$kind" "$work/$kind.n.txt" "$work/$kind.w.txt" "$label, 180 frames with 'look' typed: native = sandbox"
		"$native" "$work/$kind" --frames 180 > "$work/$kind-idle.txt" 2> /dev/null
		differ "glk:input:$kind" "$work/$kind-idle.txt" "$work/$kind.n.txt" "typing changes the $kind run"
	else
		skip "glk:$kind: no $zipname in the game folder"
	fi
done

# ---------------------------------------------------------------- refusals
echo "== refusals"
refused() { # refused <test> <dir> <key> <what>
	"$wbx" "$core" "$work/$2" --frames 5 > "$work/$2.txt" 2> "$work/$2.err"
	if grep -q "^loadError=$3" "$work/$2.txt"; then
		pass "refusal:$1: $4 ($(value "$work/$2.txt" loadError | tr '\037' ' '))"
	else
		fail "refusal:$1: $4 - $(value "$work/$2.txt" loadError | tr '\037' ' ')"
	fi
}
mkdir -p "$work/r-noslot"; printf '{}' > "$work/r-noslot/slots"; printf '{}' > "$work/r-noslot/settings"
refused no-game r-noslot error.no_game_slot "a project with no game"
mkdir -p "$work/r-text"; printf 'not a zip\n' > "$work/r-text/game.zip"; printf '{"game":["game.zip"]}' > "$work/r-text/slots"; printf '{}' > "$work/r-text/settings"
refused not-zip r-text error.not_zip "a file that is not a zip"
python3 -c 'import zipfile,sys; zipfile.ZipFile(sys.argv[1],"w").writestr("readme.txt","no game here\n")' "$work/nogame.zip"
mkwork r-nogame "$work/nogame.zip"
refused unknown r-nogame error.no_game "a zip of no game Glk knows"
python3 -c 'import zipfile,sys; zipfile.ZipFile(sys.argv[1],"w",zipfile.ZIP_BZIP2).writestr("readme.txt","no game here\n")' "$work/bzip2.zip"
mkwork r-bzip2 "$work/bzip2.zip"
refused method r-bzip2 error.zip_method "a zip member compressed with bzip2"

# ---------------------------------------------------------------- texts
echo "== texts"
tracked="$work/tracked"
mkdir -p "$tracked"
if git -C "$root" rev-parse --git-dir > /dev/null 2>&1; then
	git -C "$root" ls-files -s | awk -F '\t' '$1 !~ /^160000/ { print $2 }' | (cd "$root" && xargs cp --parents -t "$tracked")
else
	tracked="$root"
fi
if [ -n "${CHIMERA_ROOT:-}" ] && [ -f "$CHIMERA_ROOT/tools/check-core-texts.py" ]; then
	if python3 "$CHIMERA_ROOT/tools/check-core-texts.py" "$tracked" > "$work/texts.txt" 2>&1; then
		pass "texts:keys: every key the code names is in the English table, and every key is named ($(tail -1 "$work/texts.txt"))"
	else
		fail "texts:keys: $(head -5 "$work/texts.txt")"
	fi
else
	skip "texts:keys: needs CHIMERA_ROOT (Chimera's tools/check-core-texts.py)"
fi
if python3 "$root/tests/check-names.py" > "$work/names.txt" 2>&1; then
	pass "texts:names: $(tail -1 "$work/names.txt")"
else
	fail "texts:names: $(head -5 "$work/names.txt")"
fi

echo
echo "$passed passed, $fails failed, $skips skipped"
[ "$fails" -eq 0 ]
