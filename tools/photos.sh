#!/bin/bash
# renders and ages the family photographs -> game/assets/photos/N.png
cd "$(dirname "$0")/.."; mkdir -p game/assets/photos docs/film; timeout 60 bash /c/Users/SBS/godot-tools/g.sh --resolution 960x720 --position -3000,-3000 -- --test photos 2>&1 | grep -A2 "SCRIPT ERROR"
S="colorchannelmixer=.42:.42:.2:0:.35:.38:.17:0:.25:.27:.14:0,curves=all='0/.10 .5/.5 1/1',noise=alls=9:allf=u,vignette=a=.75"
for i in 0 1 2 3; do E=""; [ $i = 2 ] && E=",geq=r='r(X,Y)*clip(((X-W*.28)+(H-Y)*.35+18*sin(Y/13)+9*sin(Y/5))/46,.06,1)':g='g(X,Y)*clip(((X-W*.28)+(H-Y)*.35+18*sin(Y/13)+9*sin(Y/5))/60,.05,1)':b='b(X,Y)*clip(((X-W*.28)+(H-Y)*.35+18*sin(Y/13)+9*sin(Y/5))/75,.05,1)'"
 ffmpeg -loglevel error -y -i docs/film/raw_$i.png -vf "crop=590:720,scale=302:368,$S$E" game/assets/photos/$i.png; done
ffmpeg -loglevel error -y -i docs/film/raw_4.png -vf "crop=960:690,scale=500:360,$S,drawbox=x=${FX:-229}:y=${FY:-44}:w=42:h=50:color=0xd8cbb0:t=fill" game/assets/photos/4.png
