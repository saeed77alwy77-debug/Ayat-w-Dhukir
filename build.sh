#!/bin/bash
set -e
cd "$(dirname "$0")"
export JAVA_HOME="$PWD/tools/jdk"
export PATH="$JAVA_HOME/bin:$PATH"
BT="$PWD/tools/sdk/build-tools/34.0.0"
AJAR="$PWD/tools/sdk/platforms/android-34/android.jar"
rm -rf build && mkdir -p build/compiled build/classes build/dex
"$BT/aapt2" compile --dir app/res -o build/compiled/res.zip
# كل بيانات التطبيق مضمّنة داخل APK (app/assets/www) ليعمل دون نت من أول تثبيت.
# ملفات الحزم .bin تُحفظ دون ضغط حتى تُقرأ بنطاق بايتاتها من داخل الملف.
if [ ! -f app/assets/www/index.html ]; then echo "MISSING_EMBEDDED_ASSETS app/assets/www" >&2; exit 1; fi
"$BT/aapt2" link -o build/app-unsigned.apk -I "$AJAR" --manifest app/AndroidManifest.xml -R build/compiled/res.zip -A app/assets -0 bin --auto-add-overlay
"$JAVA_HOME/bin/javac" -encoding UTF-8 -source 8 -target 8 -bootclasspath "$AJAR" -d build/classes app/src/com/ayahwadhikr/app/MainActivity.java
"$BT/d8" --lib "$AJAR" --output build/dex build/classes/com/ayahwadhikr/app/*.class
cd build && zip -q app-unsigned.apk dex/classes.dex && cd ..
# classes.dex must be at root
cd build && zip -q app-unsigned.apk -j dex/classes.dex && zip -q -d app-unsigned.apk dex/classes.dex && cd ..
"$BT/zipalign" -f 4 build/app-unsigned.apk build/app-aligned.apk
mkdir -p keystore && chmod 700 keystore
if [ ! -f keystore/release.keystore ]; then
  PASS=$(openssl rand -base64 24)
  printf '%s' "$PASS" > keystore/keystore-password.txt && chmod 600 keystore/keystore-password.txt
  "$JAVA_HOME/bin/keytool" -genkeypair -keystore keystore/release.keystore -alias ayahwadhikr -keyalg RSA -keysize 2048 -validity 10000 -storepass "$PASS" -keypass "$PASS" -dname "CN=Ayah wa Dhikr, O=Ayah wa Dhikr, C=SA" >/dev/null 2>&1
  chmod 600 keystore/release.keystore
fi
PASS=$(cat keystore/keystore-password.txt)
"$BT/apksigner" sign --ks keystore/release.keystore --ks-pass "pass:$PASS" --key-pass "pass:$PASS" --ks-key-alias ayahwadhikr --out build/ayah-wa-dhikr.apk build/app-aligned.apk
mkdir -p ~/workspace/your_files/ayah-wa-dhikr
cp build/ayah-wa-dhikr.apk ~/workspace/your_files/ayah-wa-dhikr/ayah-wa-dhikr.apk
echo BUILD_OK
