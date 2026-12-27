#!/bin/bash
# Automated play-through, one process per chapter, in parallel. usage: tools/story.sh <ending 1|2|3> [chapters...]   ("full" = one continuous run)
E=${1:-3}; shift; C=${@:-1 2 3 4 5 6}; L=${TMPDIR:-/tmp}/story$E; mkdir -p "$L"
one(){ a="$1 one"; [ $1 = 6 ] && a=6; [ $1 = full ] && a=1
 timeout ${T:-55} bash /c/Users/SBS/godot-tools/g.sh --headless -- --test story $E $a $V > "$L/$1.log" 2>&1; echo "exit $?" >> "$L/$1.log"
 echo "== chapter $1"; grep -vE "^$|Godot Engine|^ +GDScript back" "$L/$1.log" | awk '!s[$0]++' | cut -c1-260 | head -${N:-30}; }
export -f one; export L E; printf "%s\n" $C | xargs -P 6 -I{} bash -c 'one {}'
