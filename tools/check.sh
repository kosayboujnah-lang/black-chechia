#!/bin/bash
# Imports the project and loads every script: prints parse errors only.
cd "$(dirname "$0")/.."
G="bash /c/Users/SBS/godot-tools/g.sh"
timeout 100 $G --headless --import 2>&1 | grep -A1 -E "Parse Error|Compile Error" | grep -v "depended" | head -${1:-40}
timeout 60 $G --headless -s tools/parse.gd 2>&1 | grep -A1 -E "Parse Error|Compile Error|BAD|PARSE" | head -${1:-40}
