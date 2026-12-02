#!/bin/zsh -ef
tool=${0:A:h:h}/scripts/copy-output
fixture=$(mktemp -d)
trap 'rm -rf -- "$fixture"' EXIT
cd "$fixture"
mkdir -p scripts opt/output/nested 'sync folder'
cp "$tool" scripts/
run() { ./scripts/copy-output; }
if run; then exit 1; fi
print 'VIDEO_COPY_DEST=' > .env
if run; then exit 1; fi
print "VIDEO_COPY_DEST=$fixture/missing" > .env
if run; then exit 1; fi
dest="$fixture/sync folder"
print "VIDEO_COPY_DEST=$dest" > .env
[[ $(run) == *'0 件'* ]]
print video > 'opt/output/a b.mp4'
print audio > opt/output/a.wav
print nested > opt/output/nested/b.mp4
run
cmp 'opt/output/a b.mp4' "$dest/a b.mp4"
[[ ! -e "$dest/a.wav" && ! -e "$dest/b.mp4" ]]
ln "$dest/a b.mp4" original
run
[[ original -ef "$dest/a b.mp4" ]]
print updated > 'opt/output/a b.mp4'
mkdir bin
print -l '#!/bin/sh' 'echo partial > "$2"' 'exit 1' > bin/cp
chmod +x bin/cp
if PATH="$fixture/bin:$PATH" run; then exit 1; fi
[[ original -ef "$dest/a b.mp4" && $(cat original) == video ]]
entries=("$dest"/*(DN))
(( ${#entries} == 1 ))
run
cmp 'opt/output/a b.mp4' "$dest/a b.mp4"
