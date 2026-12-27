#!/bin/bash
# Records the teaser from the real game (hidden, silent) -> site/media/teaser.mp4
cd "$(dirname "$0")/.."; o=${TMPDIR:-/tmp}; o=$(cygpath -m "$o")/teaser.avi; mkdir -p site/media
HT=${HT:-110} bash /c/Users/SBS/godot-tools/g.sh --resolution 1280x720 --write-movie "$o" --fixed-fps 30 -- --test trailer 2>&1 | grep -A2 "SCRIPT ERR"
ffmpeg -loglevel error -y -i "$o" -c:v libx264 -crf 25 -preset slow -pix_fmt yuv420p -af loudnorm=I=-18:TP=-2 -c:a aac -b:a 112k -movflags +faststart site/media/teaser.mp4 && ls -la site/media/teaser.mp4; ffprobe -v error -show_entries format=duration -of csv=p=0 site/media/teaser.mp4
