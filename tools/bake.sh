#!/bin/bash
# Bakes levels in parallel (max 4 processes). Usage: tools/bake.sh [names...]
L=${TMPDIR:-/tmp}/bake; mkdir -p $L; rm -f $L/*
N="$@"; [ -z "$N" ] && N="hara_day hara_night house oldhouse dream hub school cafe souk forge square"
one(){ timeout 110 bash /c/Users/SBS/godot-tools/g.sh --headless -s tools/bake.gd -- $1 > $L/$1.log 2>&1 & p=$!
 while kill -0 $p 2>/dev/null; do grep -qE "Parse Error|SCRIPT ERROR" $L/$1.log && { sleep 1; kill $p; taskkill //F //PID $(cat /proc/$p/winpid 2>/dev/null) //T >/dev/null 2>&1; break; }; sleep 1; done
 echo "== $1"; grep -vE "^$|Godot Engine|^OpenGL" $L/$1.log | cut -c1-200 | sort | uniq -c | sort -rn | head -12; }
export -f one; export L
printf "%s\n" $N | xargs -P 4 -I{} bash -c 'one {}'
