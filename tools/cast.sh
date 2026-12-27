#!/bin/bash
# Usage: [NEAR=1] tools/cast.sh [kinds...]  character sheet -> docs/shots/cast.jpg (faces) + cast_body.jpg
cd "$(dirname "$0")/.."; timeout 60 bash /c/Users/SBS/godot-tools/g.sh --resolution 960x540 --position -3000,-3000 -- --test cast "$@" 2>&1 | grep -A2 -E "ERROR|Error"
cd docs/shots; i=""; f=""; l=""; q=""; n=0; for s in ${@:-man hadi faraj zohra roua boy p1 p2 p3 p4}; do i="$i -i cast_$s.jpg"; f="$f[$n]crop=430:540[v$n];"; l="$l[v$n]"; q="$q${q:+|}$(( (n%5)*430 ))_$(( (n/5)*540 ))"; n=$((n+1)); done
ffmpeg -loglevel error -y $i -filter_complex "$f$l xstack=inputs=$n:layout=$q:fill=black" -frames:v 1 -q:v 3 cast.jpg
