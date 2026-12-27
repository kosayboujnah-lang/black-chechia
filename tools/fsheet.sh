#!/bin/bash
# sheet from film stills: tools/fsheet.sh out.jpg prefix cols n1 n2 ...
cd "$(dirname "$0")/../docs/film"; o=$1; p=$2; c=$3; shift 3; i=""; f=""; l=""; q=""; n=0; for s in "$@"; do i="$i -i ${p}_$s.jpg"; f="$f[$n]scale=800:-1[v$n];"; l="$l[v$n]"; q="$q${q:+|}$(( (n%c)*800 ))_$(( (n/c)*450 ))"; n=$((n+1)); done
ffmpeg -loglevel error -y $i -filter_complex "$f$l xstack=inputs=$n:layout=$q:fill=black" -frames:v 1 -q:v 4 "$o"
