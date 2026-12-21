#!/bin/sh
# Downloads the freely redistributable interactive-fiction games the GrueVM
# tests play into a folder:
#
#   advent.zip       Advent (Colossal Cave, Z-code version 5), the Z-code
#                    engine and Glk line input
#   glulxercise.zip  Andrew Plotkin's Glulxercise, the Glulx engine
#
# Both files are fetched from their public sites, checked by SHA-1, and
# packed as a zip of their folder (what a GrueVM project gives). Nothing of
# them is kept in this repository. CI runs this; locally, pass the folder to
# run-gate.sh -g <folder>.
#
# usage: tests/fetch-interactive-fiction.sh <folder>
set -eu
dest="${1:?usage: fetch-interactive-fiction.sh <folder>}"
mkdir -p "$dest"

fetch() { # fetch <name> <zip-name> <sha1> <url>
	name="$1"; zipname="$2"; sha1="$3"; url="$4"
	tmp="$dest/$name.part"
	out="$dest/$name"
	if [ ! -f "$out" ] || [ "$(sha1sum "$out" | cut -c1-40)" != "$sha1" ]; then
		curl -sfL --retry 3 -o "$tmp" "$url"
		got="$(sha1sum "$tmp" | cut -c1-40)"
		[ "$got" = "$sha1" ] || { echo "fetch-interactive-fiction: $name is $got, not $sha1" >&2; rm -f "$tmp"; exit 1; }
		mv "$tmp" "$out"
	fi
	python3 - "$out" "$name" "$dest/$zipname" <<'PY'
import sys, zipfile
src, arcname, dst = sys.argv[1:4]
with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as z:
    z.write(src, arcname)
PY
	rm -f "$out"
	echo "fetch-interactive-fiction: $zipname"
}

fetch advent.z5 advent.zip 5c0b31a5d85ca70cdd985826ab6748fb8b9d0afb \
	https://ifarchive.org/if-archive/games/zcode/Advent.z5
fetch glulxercise.ulx glulxercise.zip 89bc9849fe89455db175700a3d6a769f647db6aa \
	https://www.eblong.com/zarf/glulx/glulxercise.ulx
