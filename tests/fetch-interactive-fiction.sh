#!/bin/sh
# Downloads the freely redistributable games the GrueVM tests play into a
# folder. One game covers every Glk sub-engine, and Cloak of Darkness is
# fetched for the engines that have a port of it:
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
#   blighted.zip     Blighted Isle, version 2, a full-length TADS 3 game by
#                    Eric Eve and the larger TADS 3 test story (freeware;
#                    IFDB: https://ifdb.org/viewgame?id=9s66qxkt22kq5wv9)
#   adrift.zip       Cloak of Darkness, ADRIFT 3.9 port by Campbell Wild
#   alan3.zip        Cloak of Darkness, Alan 3 port by Thomas Nilsson
#   hugo.zip         Cloak of Darkness, Hugo port by John Menichelli and
#                    Kent Tessman
#   jacl.zip         Cloak of Darkness, JACL port by Stuart Allen, from the
#                    JACL 2.4.8 archive (JACL library GPL-2.0, game freeware)
#   quest.zip        Cloak of Darkness, Quest 3.5 port by Alex Warren
#   scott.zip        Cloak of Darkness, Scott Adams port by Sam Trenholme
#   zcode-cloak.zip  Cloak of Darkness, Roger Firth's Inform 6/Z-code original
#                    (Cloak of Darkness is freeware; IFWiki:
#                    https://www.ifwiki.org/Cloak_of_Darkness)
#   advsys.zip       Busted! by Jon Drukman (AdvSys); IFDB Freeware:
#                    https://ifdb.org/viewgame?id=v5xsbaedcb9p29bq
#   agt.zip          A Bloody Life by Quentin D. Thompson (AGT); IFDB
#                    Freeware: https://ifdb.org/viewgame?id=nxrqbrre3pcsey70
#   alan2.zip        Closet by Mikko Vuorinen (Alan 2); IFDB Freeware:
#                    https://ifdb.org/viewgame?id=2x6lamp1700wzqmu
#   archetype.zip    The Gorreven Papers by Derek T. Jones (Archetype);
#                    IFDB Freeware: https://ifdb.org/viewgame?id=abcm2cglt04exd3p
#   comprehend.zip   Transylvania by Antonio Antiochia (Comprehend). The IF
#                    Archive's games/pc/penguin says the copyright holder,
#                    Mark Pelczarski, has permitted free distribution:
#                    https://ifarchive.org/indexes/if-archive/games/pc/penguin/
#   level9.zip       Colossal Adventure from Mike Austin's Level 9 public
#                    archive, commit 02aaab0a9326292b01b213c727528e39b0d7e2a5,
#                    under Apache-2.0:
#                    https://github.com/MikeTheTechie/Level9-Public
#   magnetic.zip     dMagnetic's minitest story and picture by Thomas
#                    Dettbarn (dMagnetic 0.36, BSD-2-Clause):
#                    https://ifarchive.org/if-archive/magnetic-scrolls/interpreters/dmagnetic/dMagnetic_0.36.tar.bz2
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

tmp="$dest/.fetch.tmp"
rm -rf "$tmp"
mkdir -p "$tmp"
trap 'rm -rf "$tmp"' EXIT HUP INT TERM

# get <file> <sha1> <url>: download a file once into the temporary folder
get() {
	out="$1"; want="$2"; url="$3"
	if [ ! -f "$out" ] || [ "$(sha1sum "$out" | cut -c1-40)" != "$want" ]; then
		curl -sfL --retry 3 -o "$out.part" "$url"
		got="$(sha1sum "$out.part" | cut -c1-40)"
		[ "$got" = "$want" ] || { echo "fetch-interactive-fiction: $out is $got, not $want" >&2; rm -f "$out.part"; exit 1; }
		mv "$out.part" "$out"
	fi
}

# pack <zip> <folder> <member>...: write members at the zip's root
pack() {
	out="$1"; base="$2"; shift 2
	python3 - "$out" "$base" "$@" <<'PY'
import os, sys, zipfile
dst, base, names = sys.argv[1], sys.argv[2], sys.argv[3:]
with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as z:
    for name in names:
        z.write(os.path.join(base, name), name)
PY
}

# fetch_file <name> <zip-name> <sha1> <url>: one file saved as a project zip
fetch_file() {
	name="$1"; zipname="$2"; sha1="$3"; url="$4"
	get "$tmp/$name" "$sha1" "$url"
	pack "$dest/$zipname" "$tmp" "$name"
	echo "fetch-interactive-fiction: $zipname"
}

# fetch_zip <zip-name> <sha1> <url> <member>...: pack chosen members of an
# archive (unzip handles archives whose old compression Python cannot read)
fetch_zip() {
	zipname="$1"; sha1="$2"; url="$3"; shift 3
	get "$tmp/$zipname.src" "$sha1" "$url"
	rm -rf "$tmp/$zipname.d" && mkdir -p "$tmp/$zipname.d"
	unzip -q "$tmp/$zipname.src" -d "$tmp/$zipname.d"
	pack "$dest/$zipname" "$tmp/$zipname.d" "$@"
	echo "fetch-interactive-fiction: $zipname"
}

fetch_file advent.z5 advent.zip 5c0b31a5d85ca70cdd985826ab6748fb8b9d0afb \
	https://ifarchive.org/if-archive/games/zcode/Advent.z5
fetch_file glulxercise.ulx glulxercise.zip 89bc9849fe89455db175700a3d6a769f647db6aa \
	https://www.eblong.com/zarf/glulx/glulxercise.ulx

# TADS 2: Ditch Day Drifter. Its IF Archive zip uses a compression method
# Python's zipfile cannot unpack, so unzip extracts the game and its licence
# files and they are repacked as a plain deflated zip.
get "$tmp/ditchday.zip.src" e166e9291afad11f0c2978c7b268cd0e6a0eac50 \
	https://ifarchive.org/if-archive/games/tads/ditchday.zip
rm -rf "$tmp/ditchday.d" && mkdir -p "$tmp/ditchday.d"
unzip -q "$tmp/ditchday.zip.src" DITCH.GAM LICENSE.DDD READ.DDD -d "$tmp/ditchday.d"
pack "$dest/ditchday.zip" "$tmp/ditchday.d" DITCH.GAM LICENSE.DDD READ.DDD
echo "fetch-interactive-fiction: ditchday.zip"

# TADS 3: The Quest of the Golden Banana.
get "$dest/banana.zip" b9dc00ffc47b0aac0db3b237e3349a09e0d8e772 \
	https://ifarchive.org/if-archive/games/tads/banana.zip
echo "fetch-interactive-fiction: banana.zip"

# TADS 3: Blighted Isle, a full-length game with more objects and parser
# rules than the Tour Guide's sample story.
get "$dest/blighted.zip" d8902c2618e1fb26c82129bc023969de6539c48c \
	https://ifarchive.org/if-archive/games/tads/Blighted.zip
echo "fetch-interactive-fiction: blighted.zip"

# Cloak of Darkness ports.
fetch_zip adrift.zip c4543ca353934d66c4ae5eb5b7c26e2ce28e8ce0 \
	https://www.mipmip.org/IFrescue/rf/adrift/images/adrift.zip cloak.taf
fetch_zip alan3.zip 65d4e551e1e9c247630e95fe7859845fc1d9f27f \
	https://www.mipmip.org/IFrescue/rf/alan/images/alan.zip cloakv3.a3c
fetch_zip hugo.zip 186e300c5a3aaf05187ccd457ba314439801078a \
	https://www.mipmip.org/IFrescue/rf/hugo/images/hugo.zip cloak.hex
fetch_zip quest.zip 63ac89dc5152b2a2a3ccdf5515f7512b8e8abcf3 \
	https://www.mipmip.org/IFrescue/rf/quest/images/quest.zip cloak.asl
fetch_zip zcode-cloak.zip 1eb2e8eebed776cee4ce73726fda8368d4fce19a \
	https://www.mipmip.org/IFrescue/rf/inform/images/inform.zip Cloak.z5

# JACL Cloak: inline the JACL 2.4.8 verbs library and normalise line endings,
# as JACL's own preprocessor does.
get "$tmp/jacl.tgz" adb40cf96545590f4cc2061ae6517bafe125a5c9 \
	https://ifarchive.org/if-archive/programming/jacl/jacl-2.4.8.tgz
python3 - "$tmp/jacl.tgz" "$dest/jacl.zip" <<'PY'
import sys, tarfile, zipfile
src, dst = sys.argv[1:3]
with tarfile.open(src, "r:gz") as t:
    game = t.extractfile("jacl/games/cloak.jacl").read().decode()
    lib = t.extractfile("jacl/games/include/verbs.library").read().decode()
game = game.replace("\r\n", "\n")
lib = lib.replace("\r\n", "\n")
text = game.replace('#include "verbs.library"', lib)
text = "\n".join(line.strip() for line in text.splitlines()) + "\n"
with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as z:
    z.writestr("cloak.j2", text)
PY
echo "fetch-interactive-fiction: jacl.zip"

# Scott Adams Cloak.
get "$tmp/cloak-scott.zip" 5039173283d8a861b82235fed8d67f3b7a8fde13 \
	https://www.samiam.org/moof/cloak-scott-0.1.zip
rm -rf "$tmp/cloak-scott.d" && mkdir -p "$tmp/cloak-scott.d"
unzip -q "$tmp/cloak-scott.zip" -d "$tmp/cloak-scott.d"
pack "$dest/scott.zip" "$tmp/cloak-scott.d/Cloak-Scott" cloak.dat
echo "fetch-interactive-fiction: scott.zip"

# Freeware games for the other Glk sub-engines.
fetch_file busted.dat advsys.zip c0ebbb0c2436fcec3ce6dcaaa1ed79bd36539381 \
	https://ifarchive.org/if-archive/games/advsys/busted.dat
fetch_zip agt.zip a904042cd04779c6d88119a6e5b21c600e957e33 \
	https://ifarchive.org/if-archive/games/agt/ABloodyLife.zip \
	'BLOODY.D$$' BLOODY.DA1 BLOODY.DA2 BLOODY.DA3 BLOODY.DA4 BLOODY.DA5
fetch_zip alan2.zip 324a316c5ebf9e6b92f2aa0e634f25c415619286 \
	https://ifarchive.org/if-archive/games/alan/closet.zip CLOSET.ACD CLOSET.DAT
fetch_file gorreven.acx archetype.zip 1fafa906a2739677f624a9f94aede1b8b4c8faba \
	https://ifarchive.org/if-archive/games/archetype/gorreven.acx
get "$tmp/transpc.zip" ae2c884056ee93ee68f49700f232493da6c51178 \
	https://ifarchive.org/if-archive/games/pc/penguin/transpc.zip
rm -rf "$tmp/comprehend.d" && mkdir -p "$tmp/comprehend.d"
unzip -q "$tmp/transpc.zip" -d "$tmp/comprehend.d"
python3 - "$tmp/comprehend.d" "$dest/comprehend.zip" <<'PY'
import os, sys, zipfile
base, dst = sys.argv[1:3]
with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as z:
    for root, dirs, files in os.walk(base):
        dirs.sort()
        for name in sorted(files):
            full = os.path.join(root, name)
            z.write(full, os.path.relpath(full, base))
PY
echo "fetch-interactive-fiction: comprehend.zip"
fetch_file colossal.l9 level9.zip 16732615c75cd71e98f12b6a7702ec6b2b609e59 \
	https://raw.githubusercontent.com/MikeTheTechie/Level9-Public/02aaab0a9326292b01b213c727528e39b0d7e2a5/l9dev/regress/games.l9/colossal.l9/st.l9/gamedata.dat
get "$tmp/dmagnetic.tar.bz2" 651efc12cc18acc62b86ec7965de5f3e2124e790 \
	https://ifarchive.org/if-archive/magnetic-scrolls/interpreters/dmagnetic/dMagnetic_0.36.tar.bz2
python3 - "$tmp/dmagnetic.tar.bz2" "$dest/magnetic.zip" <<'PY'
import sys, tarfile, zipfile
src, dst = sys.argv[1:3]
with tarfile.open(src, "r:bz2") as t:
    mag = t.extractfile("dMagnetic_0.36/testcode/minitest.mag").read()
    gfx = t.extractfile("dMagnetic_0.36/testcode/minitest.gfx").read()
with zipfile.ZipFile(dst, "w", zipfile.ZIP_DEFLATED) as z:
    z.writestr("minitest.mag", mag)
    z.writestr("minitest.gfx", gfx)
PY
echo "fetch-interactive-fiction: magnetic.zip"
