#!/bin/bash

ANDROID_HOME="${ANDROID_HOME:-$HOME/Android/Sdk}"
ANDROID_JAR="$ANDROID_HOME/platforms/android-36/android.jar"

if [ ! -f "$ANDROID_JAR" ]; then
    echo "Error: android.jar not found at $ANDROID_JAR"
    echo "Please install Android SDK platform 36 or adjust the path"
    exit 1
fi

echo "Compiling resources..."
aapt2 compile --dir res -o compiled_res.zip

echo "Linking APK..."
aapt2 link -o CameraSoundOverlay_unsigned.apk \
    -I "$ANDROID_JAR" \
    --manifest AndroidManifest.xml \
    compiled_res.zip \
    --auto-add-overlay

if [ ! -f "CameraSoundOverlay_unsigned.apk" ]; then
    echo "Error: APK creation failed!"
    exit 1
fi

echo "APK created successfully. Signing..."

apksigner sign --ks ~/Downloads/msgbot.jks \
    --ks-pass pass:tlqkftorl01! \
    --out CameraSoundOverlay.apk \
    CameraSoundOverlay_unsigned.apk

if [ -f "CameraSoundOverlay.apk" ]; then
    echo "Success! Signed APK: CameraSoundOverlay.apk"
    apksigner verify CameraSoundOverlay.apk
else
    echo "Error: Signing failed!"
fi
