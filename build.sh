#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")"
: "${BT:?set BT to Android build-tools 35}" "${ANDROID_JAR:?set ANDROID_JAR to platform 35 android.jar}" "${SIGN_KEY:?set SIGN_KEY to a keystore}" "${KEY_PASS:?set KEY_PASS to its password}"
mkdir -p build/classes
"$BT/aapt2" compile --dir res -o build/res.zip
"$BT/aapt2" link -I "$ANDROID_JAR" --manifest AndroidManifest.xml -A assets -o build/base.apk build/res.zip
if [ -n "${ECJ:-}" ]; then
 java -jar "$ECJ" -nowarn -proc:none -1.8 -cp "$ANDROID_JAR" -d build/classes src/*.java
else
 javac -source 8 -target 8 -classpath "$ANDROID_JAR" -d build/classes src/*.java
fi
"$BT/d8" --min-api 26 --lib "$ANDROID_JAR" --output build build/classes/ph/kamurafield/guide/*.class
(cd build && zip -q base.apk classes.dex)
"$BT/zipalign" -p -f 4 build/base.apk build/aligned.apk
"$BT/apksigner" sign --ks "$SIGN_KEY" --ks-pass env:KEY_PASS --out RiseFieldGuide.apk build/aligned.apk
"$BT/apksigner" verify --verbose RiseFieldGuide.apk
