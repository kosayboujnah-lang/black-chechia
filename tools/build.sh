#!/bin/bash
# Release builds: tools/build.sh [web|windows]...   -> export/web, export/windows/BlackChechia-Windows.zip
cd "$(dirname "$0")/.."; for t in ${@:-web windows}; do n=Web; [ $t = windows ] && n=Windows; mkdir -p export/$t; bash /c/Users/SBS/godot-tools/g.sh --headless --export-release $n 2>&1 | grep -E "SCRIPT|^ERROR"; done
if [ -f export/windows/BlackChechia.exe ]; then python - <<'P'
import zipfile,os
z=zipfile.ZipFile('export/windows/BlackChechia-Windows.zip','w',zipfile.ZIP_DEFLATED,compresslevel=9); z.write('export/windows/BlackChechia.exe','BlackChechia/BlackChechia.exe'); z.write('tools/windows-readme.txt','BlackChechia/README.txt'); z.close()
P
fi; ls -la export/web export/windows; (cd export/windows; sha256sum *.zip)
