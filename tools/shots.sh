#!/bin/bash
# Renders stills with the real renderer into docs/shots, then a contact sheet. usage: tools/shots.sh [names or levels]
cd "$(dirname "$0")/.."; timeout 100 bash /c/Users/SBS/godot-tools/g.sh --resolution 960x540 --position -3000,-3000 -- --test shots "$@" 2>&1 | grep -E "draws|ERR|at:" | head -60
