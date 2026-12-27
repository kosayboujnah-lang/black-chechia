#!/bin/bash
# Reviews a chapter as the player sees it: tools/film.sh <chapter> <step> <seconds between stills> [ending]  -> docs/film/<chapter><step>_NNN.jpg
cd "$(dirname "$0")/.."; timeout 105 bash /c/Users/SBS/godot-tools/g.sh --resolution 960x540 --position -3000,-3000 -- --test film "$@" 2>&1 | grep -vE "^$|Godot Eng|OpenGL" | head -60
