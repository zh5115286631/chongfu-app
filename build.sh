#!/usr/bin/env bash
# 不用 Gradle：aapt2 + javac + d8 + zipalign + apksigner
set -e
cd "$(dirname "$0")"

SDK="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-/usr/local/lib/android/sdk}}"
BT="$(ls "$SDK/build-tools" | sort -V | tail -1)"
PLAT="$(ls "$SDK/platforms" | sort -V | tail -1)"
JAR="$SDK/platforms/$PLAT/android.jar"
AAPT2="$SDK/build-tools/$BT/aapt2"
ZIPALIGN="$SDK/build-tools/$BT/zipalign"
APKSIGNER="$SDK/build-tools/$BT/apksigner"
D8="$SDK/build-tools/$BT/d8"
echo "SDK=$SDK  build-tools=$BT  platform=$PLAT"

# 1) 图标：仓库里存 base64 文本，这里解码成 png
mkdir -p res/mipmap-xxhdpi
base64 -d icon.b64 > res/mipmap-xxhdpi/ic_launcher.png

# 2) 编译资源 + 链接 APK（同时生成 R.java）
rm -rf build
mkdir -p build/gen build/classes build/dex
"$AAPT2" compile --dir res -o build/res.zip
"$AAPT2" link -o build/app-unsigned.apk -I "$JAR" \
  --manifest AndroidManifest.xml \
  -A assets \
  --java build/gen \
  --min-sdk-version 21 --target-sdk-version 33 \
  build/res.zip

# 3) 编译 Java
find build/gen src -name '*.java' > build/sources.txt
javac -source 8 -target 8 -encoding UTF-8 -bootclasspath "$JAR" \
  -d build/classes @build/sources.txt

# 4) 转 dex 并塞进 APK
"$D8" --lib "$JAR" --min-api 21 --output build/dex $(find build/classes -name '*.class')
(cd build/dex && zip -q -j ../app-unsigned.apk classes.dex)

# 5) 对齐 + 签名
"$ZIPALIGN" -f 4 build/app-unsigned.apk build/app-aligned.apk
keytool -genkeypair -keystore build/ks.jks -storepass android -keypass android \
  -alias duwo -keyalg RSA -keysize 2048 -validity 10000 \
  -dname "CN=duwo,OU=duwo,O=duwo,L=CN,ST=CN,C=CN" > /dev/null 2>&1
"$APKSIGNER" sign --ks build/ks.jks --ks-pass pass:android --key-pass pass:android \
  --out build/chongfu-tiqu.apk build/app-aligned.apk

ls -l build/chongfu-tiqu.apk
