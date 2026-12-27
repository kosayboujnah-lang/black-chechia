#!/bin/bash
# sculpt + bake characters. Usage: [PART=head|body] tools/people.sh [kinds...]
cd "$(dirname "$0")/.."; python tools/make_people.py "$@" 2>&1 | tail -${N:-3} | cut -c1-300; S=""; for k in "$@"; do for q in ${PART:-head body}; do S="$S ${k}_$q"; done; done
timeout 60 bash /c/Users/SBS/godot-tools/g.sh --headless --import >/dev/null 2>&1 &
bash /c/Users/SBS/godot-tools/g.sh --headless -s tools/bake_people.gd -- $S 2>&1 | grep -E "ERROR|v " | cut -c1-160
wait
