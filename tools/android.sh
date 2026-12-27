#!/bin/bash
# Signed APK: KEYDIR=<folder outside the repository with credentials-release.keystore and credentials-password.txt> tools/android.sh
cd "$(dirname "$0")/.."; : "${KEYDIR:?set KEYDIR}"; mkdir -p export/android
export GODOT_ANDROID_KEYSTORE_RELEASE_PATH="$(cygpath -m "$KEYDIR")/credentials-release.keystore" GODOT_ANDROID_KEYSTORE_RELEASE_USER=blackchechia GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD="$(cat "$KEYDIR/credentials-password.txt")"
bash $HOME/godot-tools/g.sh --headless --export-release Android 2>&1 | grep -E "SCRIPT|ERROR|rror:"; ls -la export/android; sha256sum export/android/*.apk
