#!/bin/bash
# run-gate.sh - GrueVM's tests: the native reference (run-native) and the
# sandbox (core.wbx through run-wbx) are the same machine.
#
# The test games are freely redistributable interactive-fiction games from
# tests/fetch-interactive-fiction.sh: Advent (Z-code), Glulxercise (Glulx),
# Ditch Day Drifter (TADS 2), The Quest of the Golden Banana (TADS 3), one
# freeware game for each of the other Glk sub-engines, and Cloak of Darkness
# ports (with full winning walkthroughs) for the engines that have one.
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
same_after() { # same_after <test> <run.n> <run.w> <reference.n> <what>
	digests "$2" > "$2.d"
	digests "$3" > "$3.d"
	local ra rb
	ra="$(value "$2" tailVideoHash)"
	rb="$(value "$4" tailVideoHash)"
	if grep -q '^frames=' "$2.d" && cmp -s "$2.d" "$3.d" && [ -n "$ra" ] && [ "$ra" = "$rb" ]; then
		pass "$1: $5"
	else
		fail "$1: $5 (native/sandbox differ or the final screen is not the reference's)"
	fi
}
same_and_differs() { # same_and_differs <test> <run.n> <run.w> <other.n> <what>
	digests "$2" > "$2.d"
	digests "$3" > "$3.d"
	digests "$4" > "$4.d"
	if grep -q '^frames=' "$2.d" && cmp -s "$2.d" "$3.d" && ! cmp -s "$4.d" "$2.d"; then
		pass "$1: $5"
	else
		fail "$1: $5 (native/sandbox differ, or the click did not change the run)"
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

# ---------------------------------------------------------------- Glk sub-engines
# One freeware game per Glk sub-engine not already covered above. The
# games with Cloak of Darkness ports also have a winning-walkthrough test
# below; these smoke tests type "look" (or Enter for Magnetic Moon's
# minitest) and compare native against sandbox and idle against input.
echo "== Glk sub-engines"
while IFS='|' read -r id zipname label; do
	[ -n "$id" ] || continue
	if zip="$(game_zip "$zipname")"; then
		mkwork "eng-$id" "$zip"
		both "$id" "eng-$id" 180 "${type_look[@]}"
		same "glk:$id" "$work/$id.n.txt" "$work/$id.w.txt" "$label, 180 frames with 'look' typed: native = sandbox"
		"$native" "$work/eng-$id" --frames 180 > "$work/$id-idle.txt" 2> /dev/null
		differ "glk:input:$id" "$work/$id-idle.txt" "$work/$id.n.txt" "typing changes the $id run"
	else
		skip "glk:$id: no $zipname in the game folder"
	fi
done <<'EOF'
advsys|advsys.zip|Busted! (AdvSys)
adrift|adrift.zip|Cloak of Darkness (ADRIFT)
alan2|alan2.zip|Closet (Alan 2)
alan3|alan3.zip|Cloak of Darkness (Alan 3)
archetype|archetype.zip|The Gorreven Papers (Archetype)
comprehend|comprehend.zip|Transylvania (Comprehend)
hugo|hugo.zip|Cloak of Darkness (Hugo)
jacl|jacl.zip|Cloak of Darkness (JACL)
level9|level9.zip|Colossal Adventure (Level 9)
quest|quest.zip|Cloak of Darkness (Quest)
scott|scott.zip|Cloak of Darkness (Scott Adams)
EOF

if zip="$(game_zip agt.zip)"; then
	echo "== A Bloody Life (AGT)"
	mkwork eng-agt "$zip"
	agt_wake=(--press 40:KeyEnter:1 --press 60:KeyEnter:1 --press 80:KeyEnter:1 --press 100:KeyEnter:1 --press 120:KeyEnter:1)
	agt_look=(--press 160:KeyL:1 --press 162:KeyO:1 --press 164:KeyO:1 --press 166:KeyK:1 --press 168:KeyEnter:1)
	both agt eng-agt 260 "${agt_wake[@]}" "${agt_look[@]}"
	same glk:agt "$work/agt.n.txt" "$work/agt.w.txt" "A Bloody Life (AGT), 260 frames with 'look' typed: native = sandbox"
	"$native" "$work/eng-agt" --frames 260 "${agt_wake[@]}" > "$work/agt-idle.txt" 2> /dev/null
	differ glk:input:agt "$work/agt-idle.txt" "$work/agt.n.txt" "typing changes the agt run"
else
	skip "glk:agt: no agt.zip in the game folder"
fi

if zip="$(game_zip magnetic.zip)"; then
	echo "== dMagnetic minitest (Magnetic Scrolls)"
	mkwork eng-magnetic "$zip"
	both magnetic eng-magnetic 180 --press 30:KeyEnter:1
	same glk:magnetic "$work/magnetic.n.txt" "$work/magnetic.w.txt" "dMagnetic minitest (Magnetic Scrolls), 180 frames with Enter pressed: native = sandbox"
	"$native" "$work/eng-magnetic" --frames 180 > "$work/magnetic-idle.txt" 2> /dev/null
	differ glk:input:magnetic "$work/magnetic-idle.txt" "$work/magnetic.n.txt" "pressing Enter changes the magnetic run"
else
	skip "glk:magnetic: no magnetic.zip in the game folder"
fi

# ---------------------------------------------------------------- Cloak of Darkness
# Every fetched Cloak of Darkness port is played through its winning
# walkthrough (Foyer -> west -> remove/drop/hang the cloak -> east -> south
# -> read message), comparing native against sandbox and against an idle run.
echo "== Cloak of Darkness"
cloak_run() { # cloak_run <id> <zip> <label> <start> <step> <gap> <frames> <command...>
	local id="$1" zipname="$2" label="$3" start="$4" step="$5" gap="$6" frames="$7"
	shift 7
	if ! zip="$(game_zip "$zipname")"; then
		skip "glk:cloak:$id: no $zipname in the game folder"
		return
	fi
	mkwork "cloak-$id" "$zip"
	local args=() frame="$start" cmd c k i
	for cmd in "$@"; do
		for ((i = 0; i < ${#cmd}; i++)); do
			c="${cmd:$i:1}"
			if [ "$c" = " " ]; then k=KeySpace; else k="Key${c^^}"; fi
			args+=(--press "$frame:$k:1")
			frame=$((frame + step))
		done
		args+=(--press "$frame:KeyEnter:1")
		frame=$((frame + gap))
	done
	both "cloak-$id" "cloak-$id" "$frames" "${args[@]}"
	same "glk:cloak:$id" "$work/cloak-$id.n.txt" "$work/cloak-$id.w.txt" "$label winning walkthrough: native = sandbox"
	"$native" "$work/cloak-$id" --frames "$frames" > "$work/cloak-$id-idle.txt" 2> /dev/null
	differ "glk:cloak:input:$id" "$work/cloak-$id-idle.txt" "$work/cloak-$id.n.txt" "Cloak walkthrough changes the $label run"
}
cloak_run adrift adrift.zip "Cloak of Darkness (ADRIFT)" 90 2 25 450 west "remove cloak" "put cloak on hook" east south "read message"
cloak_run alan3 alan3.zip "Cloak of Darkness (Alan 3)" 90 2 25 450 west "remove cloak" "put cloak on hook" east south "read message"
cloak_run hugo hugo.zip "Cloak of Darkness (Hugo)" 90 2 25 450 west "remove cloak" "put cloak on hook" east south "read message"
cloak_run jacl jacl.zip "Cloak of Darkness (JACL)" 90 2 25 500 west "take off cloak" "hang it on the hook" east south "read message"
cloak_run quest quest.zip "Cloak of Darkness (Quest)" 90 2 25 450 west "put cloak on hook" east south "read message"
cloak_run scott scott.zip "Cloak of Darkness (Scott Adams)" 90 2 25 450 west "drop cloak" east south "read message"
cloak_run zcode zcode-cloak.zip "Cloak of Darkness (Z-code)" 90 2 25 450 west "remove cloak" "put cloak on hook" east south "read message"

# ---------------------------------------------------------------- Input and graphics
echo "== Input and graphics"

if zip="$(game_zip advent.zip)"; then
	mkwork input-z "$zip"

	# Line editing: type xlookq, Backspace, five Left arrows, Delete,
	# four Right arrows and Enter -> the line reads "look". The screen
	# after input must be the same as typing "look" directly, and native
	# and sandbox must agree.
	"$native" "$work/input-z" --frames 180 "${type_look[@]}" > "$work/edit-ref.txt" 2> /dev/null
	edit=()
	f=30
	for k in KeyX KeyL KeyO KeyO KeyK KeyQ; do
		edit+=(--press "$f:$k:1")
		f=$((f + 2))
	done
	edit+=(--press "$f:KeyBackspace:1")
	f=$((f + 2))
	for i in 1 2 3 4 5; do
		edit+=(--press "$f:KeyLeft:1")
		f=$((f + 2))
	done
	edit+=(--press "$f:KeyDelete:1")
	f=$((f + 2))
	for i in 1 2 3 4; do
		edit+=(--press "$f:KeyRight:1")
		f=$((f + 2))
	done
	edit+=(--press "$f:KeyEnter:1")
	both edit input-z 180 "${edit[@]}"
	same_after glk:input:edit "$work/edit.n.txt" "$work/edit.w.txt" "$work/edit-ref.txt" \
		"Backspace, Delete and Left/Right arrows edit the line to 'look': native = sandbox, same screen"

	# Mouse clicks: dragging with the left button selects text and
	# redraws the window; moving the pointer without the button does not.
	mouse_move=(--press 30:X=8000,Y=8000:20 --press 35:X=32000,Y=16000:1)
	mouse_drag=(--press 30:MouseLeftButton,X=8000,Y=8000:20 --press 35:X=32000,Y=16000:1)
	"$native" "$work/input-z" --frames 180 "${mouse_move[@]}" > "$work/mouse-move.txt" 2> /dev/null
	both mouse input-z 180 "${mouse_drag[@]}"
	same_and_differs glk:input:mouse "$work/mouse.n.txt" "$work/mouse.w.txt" "$work/mouse-move.txt" \
		"left-button click and drag selects text (a visible redraw): native = sandbox"

	# Mouse wheel scrolls the text buffer when it has scrollback.
	mouse_wheel=(--press 30:MouseWheelUp:1 --press 50:MouseWheelDown:1)
	"$native" "$work/input-z" --frames 180 "${mouse_wheel[@]}" > "$work/wheel.txt" 2> /dev/null
	differ glk:input:wheel "$work/edit-ref.txt" "$work/wheel.txt" "the mouse wheel changes the text view"
else
	skip "glk:input:edit: no advent.zip in the game folder"
fi

if zip="$(game_zip glulxercise.zip)"; then
	mkwork input-g "$zip"

	# Shift: "?" is the Glulxercise help alias, typed with Shift+Slash.
	# A following help scrolls the echoed input line off the screen, so
	# the final screen matches two "help" commands, while "/" does not.
	punct_help=(--press 30:KeyH:1 --press 32:KeyE:1 --press 34:KeyL:1 --press 36:KeyP:1 --press 38:KeyEnter:1)
	f=60
	for w in h e l p; do
		punct_help+=(--press "$f:Key${w^^}:1")
		f=$((f + 2))
	done
	punct_help+=(--press "$f:KeyEnter:1")
	"$native" "$work/input-g" --frames 180 "${punct_help[@]}" > "$work/punct-ref.txt" 2> /dev/null
	punct_shift=(--press 30:KeyLeftShift,KeySlash:1 --press 32:KeyEnter:1)
	f=60
	for w in h e l p; do
		punct_shift+=(--press "$f:Key${w^^}:1")
		f=$((f + 2))
	done
	punct_shift+=(--press "$f:KeyEnter:1")
	both punct input-g 180 "${punct_shift[@]}"
	same_after glk:input:punctuation "$work/punct.n.txt" "$work/punct.w.txt" "$work/punct-ref.txt" \
		"Shift+Slash types '?' (Glulxercise's help alias): native = sandbox, same screen"
	punct_slash=(--press 30:KeySlash:1 --press 32:KeyEnter:1)
	f=60
	for w in h e l p; do
		punct_slash+=(--press "$f:Key${w^^}:1")
		f=$((f + 2))
	done
	punct_slash+=(--press "$f:KeyEnter:1")
	"$native" "$work/input-g" --frames 180 "${punct_slash[@]}" > "$work/punct-slash.txt" 2> /dev/null
	differ glk:input:punctuation:shift "$work/punct-ref.txt" "$work/punct-slash.txt" \
		"Shift+Slash is different from unshifted Slash"

	# CapsLock: CapsLock then help types uppercase HELP, matching Shift+HELP.
	shift_upper=()
	f=30
	for w in KeyH KeyE KeyL KeyP; do
		shift_upper+=(--press "$f:KeyLeftShift,$w:1")
		f=$((f + 2))
	done
	shift_upper+=(--press "$f:KeyEnter:1")
	"$native" "$work/input-g" --frames 180 "${shift_upper[@]}" > "$work/caps-ref.txt" 2> /dev/null
	caps=(--press 20:KeyCapsLock:1)
	f=30
	for w in h e l p; do
		caps+=(--press "$f:Key${w^^}:1")
		f=$((f + 2))
	done
	caps+=(--press "$f:KeyEnter:1")
	both caps input-g 180 "${caps[@]}"
	same_after glk:input:capslock "$work/caps.n.txt" "$work/caps.w.txt" "$work/caps-ref.txt" \
		"CapsLock types uppercase like Shift: native = sandbox, same screen"
else
	skip "glk:input:punctuation: no glulxercise.zip in the game folder"
fi

if zip="$(game_zip comprehend.zip)"; then
	mkwork graphics "$zip"
	"$native" "$work/graphics" --frames 180 "${type_look[@]}" --screenshot "179:$work/graphics.n.tga" > "$work/graphics.n.txt" 2> /dev/null
	"$wbx" "$core" "$work/graphics" --frames 180 "${type_look[@]}" --screenshot "179:$work/graphics.w.tga" > "$work/graphics.w.txt" 2> /dev/null
	digests "$work/graphics.n.txt" > "$work/graphics.n.d"
	digests "$work/graphics.w.txt" > "$work/graphics.w.d"
	if ! cmp -s "$work/graphics.n.d" "$work/graphics.w.d"; then
		fail "glk:graphics: native and sandbox digests differ"
	elif ! python3 "$root/tests/compare-pictures.py" "$work/graphics.n.tga" "$work/graphics.w.tga" > "$work/graphics-pic.txt" 2>&1; then
		fail "glk:graphics: $(cat "$work/graphics-pic.txt")"
	elif ! pic="$(python3 "$root/tests/picture-coverage.py" "$work/graphics.n.tga" 32 20000 1000 2>&1)"; then
		fail "glk:graphics: $pic"
	else
		pass "glk:graphics: Transylvania's pictures and text are drawn, native = sandbox ($pic)"
	fi
else
	skip "glk:graphics: no comprehend.zip in the game folder"
fi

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
