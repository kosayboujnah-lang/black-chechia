#!/bin/bash
# contact sheet of stills: tools/sheet.sh out.jpg cols name...
cd "$(dirname "$0")/../docs/shots"; o=$1; c=$2; shift 2; i=""; f=""; n=0; for s in "$@"; do i="$i -i $s.jpg"; f="$f[$n]scale=640:-1[v$n];"; l="$l[v$n]"; p="$p${p:+|}$(( (n%c)*640 ))_$(( (n/c)*360 ))"; n=$((n+1)); done
ffmpeg -loglevel error -y $i -filter_complex "$f$l xstack=inputs=$n:layout=$p:fill=black" -frames:v 1 -q:v 4 "$o"
