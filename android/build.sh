#!/usr/bin/env bash
# Builds the Android APK from ../index.html without Gradle.
# Needs: JDK 17+, ANDROID_HOME with platforms;android-34 and build-tools;34.0.0.
set -euo pipefail
cd "$(dirname "$0")"
SDK="${ANDROID_HOME:-/opt/android-sdk}"
BT="$SDK/build-tools/34.0.0"
JAR="$SDK/platforms/android-34/android.jar"
OUT=build
rm -rf "$OUT" && mkdir -p "$OUT/assets" "$OUT/classes" "$OUT/gen" "$OUT/dex"

# 1. Assets: the web game, with the CDN libraries swapped for local copies (works offline)
cp libs/three.min.js libs/cannon.min.js "$OUT/assets/"
sed \
  -e 's#https://cdnjs.cloudflare.com/ajax/libs/three.js/r128/three.min.js#three.min.js#' \
  -e 's#https://cdnjs.cloudflare.com/ajax/libs/cannon.js/0.6.2/cannon.min.js#cannon.min.js#' \
  -e 's#<head>#<head>\n<script>if(window.AndroidBridge){navigator.vibrate=function(p){var ms=Array.isArray(p)?p.reduce(function(a,b,i){return i%2?a:a+b},0):+p;window.AndroidBridge.vibrate(ms|0);return true;};}</script>#' \
  ../index.html > "$OUT/assets/index.html"
grep -q 'cdnjs' "$OUT/assets/index.html" && { echo "CDN link left in index.html"; exit 1; }

# 2. Resources
"$BT/aapt2" compile --dir res -o "$OUT/res.zip"
"$BT/aapt2" link -o "$OUT/unsigned.apk" -I "$JAR" --manifest AndroidManifest.xml \
  -A "$OUT/assets" --java "$OUT/gen" "$OUT/res.zip"

# 3. Code
javac --release 8 -nowarn -classpath "$JAR" -d "$OUT/classes" $(find src "$OUT/gen" -name '*.java')
(cd "$OUT/classes" && jar cf ../classes.jar .)
"$BT/d8" --release --min-api 24 --lib "$JAR" --output "$OUT/dex" "$OUT/classes.jar"
(cd "$OUT/dex" && zip -q -u ../unsigned.apk classes.dex)

# 4. Align and sign
KS="${KEYSTORE:-butter-squishy.keystore}"
if [ ! -f "$KS" ]; then
  keytool -genkeypair -keystore "$KS" -storepass android -keypass android -alias butter \
    -keyalg RSA -keysize 2048 -validity 10000 -dname "CN=Butter Squishy" 2>/dev/null
fi
"$BT/zipalign" -f -p 4 "$OUT/unsigned.apk" "$OUT/aligned.apk"
"$BT/apksigner" sign --ks "$KS" --ks-pass pass:android --key-pass pass:android \
  --ks-key-alias butter --out "$OUT/butter-squishy.apk" "$OUT/aligned.apk"
"$BT/apksigner" verify "$OUT/butter-squishy.apk"
echo "APK: $(pwd)/$OUT/butter-squishy.apk"
