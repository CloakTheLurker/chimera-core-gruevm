#!/bin/sh
# Downloads the freely redistributable interactive-fiction games the GrueVM
# tests play into a folder:
#
#   advent.zip       Advent (Colossal Cave, Z-code version 5), the Z-code
#                    engine and Glk line input. IFDB lists it as Freeware:
#                    https://ifdb.org/viewgame?id=fft6pu91j85y4acv
#   glulxercise.zip  Andrew Plotkin's Glulxercise, the Glulx engine. Its
#                    source header puts it in the public domain.
#   ditchday.zip     Ditch Day Drifter (TADS 2 freeware). The archive carries
#                    LICENSE.DDD, which grants free, unmodified distribution.
#   banana.zip       The Quest of the Golden Banana, the TADS 3 Tour Guide
#                    sample game by Eric Eve (freeware; IFDB:
#                    https://ifdb.org/viewgame?id=t0fqtq0u3uc327nq)
#
# The files are fetched from their public sites, checked by SHA-1, and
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
	python3 -c '
import sys, zipfile
src, arcname, dst = sys.argv[1:4]
with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as z:
    z.write(src, arcname)
' "$out" "$name" "$dest/$zipname"
	rm -f "$out"
	echo "fetch-interactive-fiction: $zipname"
}

fetch advent.z5 advent.zip 5c0b31a5d85ca70cdd985826ab6748fb8b9d0afb \
	https://ifarchive.org/if-archive/games/zcode/Advent.z5
fetch glulxercise.ulx glulxercise.zip 89bc9849fe89455db175700a3d6a769f647db6aa \
	https://www.eblong.com/zarf/glulx/glulxercise.ulx

# TADS 2: Ditch Day Drifter. Its IF Archive zip uses a compression method
# Python's zipfile cannot unpack, so unzip extracts the game and its licence
# files and they are repacked as a plain deflated zip.
want=e166e9291afad11f0c2978c7b268cd0e6a0eac50
tmp="$dest/ditchday.orig.zip"
out="$dest/ditchday.zip"
if [ ! -f "$out" ] || [ "$(unzip -l "$out" 2>/dev/null | grep -c DITCH.GAM)" -ne 1 ]; then
	curl -sfL --retry 3 -o "$tmp" https://ifarchive.org/if-archive/games/tads/ditchday.zip
	got="$(sha1sum "$tmp" | cut -c1-40)"
	[ "$got" = "$want" ] || { echo "fetch-interactive-fiction: ditchday.zip is $got, not $want" >&2; rm -f "$tmp"; exit 1; }
	rm -rf "$dest/ditchday.tmp" && mkdir -p "$dest/ditchday.tmp"
	unzip -q "$tmp" DITCH.GAM LICENSE.DDD READ.DDD -d "$dest/ditchday.tmp"
	python3 -c '
import os, sys, zipfile
src, dst = sys.argv[1:3]
with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as z:
    for n in ("DITCH.GAM", "LICENSE.DDD", "READ.DDD"):
        z.write(os.path.join(src, n), n)
' "$dest/ditchday.tmp" "$out"
	rm -rf "$tmp" "$dest/ditchday.tmp"
fi
echo "fetch-interactive-fiction: ditchday.zip"

# TADS 3: The Quest of the Golden Banana.
fetch_cached_zip() { # fetch_cached_zip <zip-name> <sha1> <url>
	zipname="$1"; sha1="$2"; url="$3"
	out="$dest/$zipname"
	if [ ! -f "$out" ] || [ "$(sha1sum "$out" | cut -c1-40)" != "$sha1" ]; then
		curl -sfL --retry 3 -o "$out.part" "$url"
		got="$(sha1sum "$out.part" | cut -c1-40)"
		[ "$got" = "$sha1" ] || { echo "fetch-interactive-fiction: $zipname is $got, not $sha1" >&2; rm -f "$out.part"; exit 1; }
		mv "$out.part" "$out"
	fi
	echo "fetch-interactive-fiction: $zipname"
}
fetch_cached_zip banana.zip b9dc00ffc47b0aac0db3b237e3349a09e0d8e772 \
	https://ifarchive.org/if-archive/games/tads/banana.zip
