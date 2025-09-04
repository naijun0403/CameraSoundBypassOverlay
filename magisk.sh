#!/bin/bash

MODULE_NAME="CameraSoundDisabler"
MODULE_ID="camerasound_disabler"
MODULE_VERSION="v1.0"
MODULE_VERSIONCODE="1"
MODULE_AUTHOR="naijun0403"
MODULE_DESCRIPTION="Disables forced camera shutter sound globally"

APK_FILE="CameraSoundOverlay.apk"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

if [ ! -f "$APK_FILE" ]; then
    echo -e "${RED}Error: $APK_FILE not found!${NC}"
    exit 1
fi

echo -e "${GREEN}Creating Magisk Module: $MODULE_NAME${NC}"

rm -rf "$MODULE_NAME"
mkdir -p "$MODULE_NAME"
cd "$MODULE_NAME"

mkdir -p META-INF/com/google/android
mkdir -p system/product/overlay
mkdir -p system/vendor/overlay

cp "../$APK_FILE" system/product/overlay/
cp "../$APK_FILE" system/vendor/overlay/

cat > module.prop <<PROPEND
id=$MODULE_ID
name=$MODULE_NAME
version=$MODULE_VERSION
versionCode=$MODULE_VERSIONCODE
author=$MODULE_AUTHOR
description=$MODULE_DESCRIPTION
PROPEND

cat > system.prop <<SYSPROPEND
# Disable camera sound via system property
audio.camerasound.force=false
persist.audio.camerasound.force=false
SYSPROPEND

cat > service.sh <<'SERVICEEND'
#!/system/bin/sh
# This script will be executed in late_start service mode

# Wait for boot to complete
while [ "$(getprop sys.boot_completed)" != "1" ]; do
    sleep 1
done

# Force disable camera sound property
resetprop audio.camerasound.force false
resetprop persist.audio.camerasound.force false

# Enable overlay
OVERLAY_PKG=$(cmd overlay list | grep -E "camerasound|CameraSound" | awk '{print $1}' | sed 's/\[.\]//')
if [ ! -z "$OVERLAY_PKG" ]; then
    cmd overlay enable "$OVERLAY_PKG"
    cmd overlay set-priority "$OVERLAY_PKG" highest
fi

echo "Camera Sound Disabler: Service executed" > /cache/camerasound.log
SERVICEEND

cat > post-fs-data.sh <<'POSTFSEND'
#!/system/bin/sh
# This script will be executed in post-fs-data mode

# Set properties early
resetprop audio.camerasound.force false
resetprop persist.audio.camerasound.force false
POSTFSEND

cat > customize.sh <<'CUSTOMIZEEND'
#!/system/bin/sh

ui_print " "
ui_print "********************************"
ui_print "  Camera Sound Disabler Module  "
ui_print "********************************"
ui_print " "
ui_print "- Disabling forced camera sound"
ui_print "- Installing overlay APK"
ui_print " "

# Check Android version
API=$(getprop ro.build.version.sdk)
if [ "$API" -lt 29 ]; then
    ui_print "! Warning: This module is for Android 10+"
fi

# Set permissions
set_perm_recursive $MODPATH/system 0 0 0755 0644
set_perm $MODPATH/service.sh 0 0 0755
set_perm $MODPATH/post-fs-data.sh 0 0 0755

ui_print "- Installation complete!"
ui_print " "
CUSTOMIZEEND

cat > META-INF/com/google/android/updater-script <<'UPDATEREND'
#MAGISK
UPDATEREND

cat > META-INF/com/google/android/update-binary <<'UPDATEBINARYEND'
#!/sbin/sh

umask 022
ui_print() { echo "$1"; }

require_new_magisk() {
  ui_print "*******************************"
  ui_print " Please install Magisk v20.4+! "
  ui_print "*******************************"
  exit 1
}

OUTFD=$2
ZIPFILE=$3

mount /data 2>/dev/null

[ -f /data/adb/magisk/util_functions.sh ] || require_new_magisk
. /data/adb/magisk/util_functions.sh
[ $MAGISK_VER_CODE -lt 20400 ] && require_new_magisk

install_module
exit 0
UPDATEBINARYEND

chmod 755 META-INF/com/google/android/update-binary
chmod 755 service.sh
chmod 755 post-fs-data.sh
chmod 755 customize.sh

cd ..
ZIP_NAME="${MODULE_ID}_${MODULE_VERSION}.zip"
echo -e "${YELLOW}Creating ZIP: $ZIP_NAME${NC}"

rm -f "$ZIP_NAME"
cd "$MODULE_NAME"
zip -r9 "../$ZIP_NAME" . -x "*.DS_Store" "*.git*"
cd ..

if [ -f "$ZIP_NAME" ]; then
    echo -e "${GREEN}✓ Success! Module: $ZIP_NAME${NC}"
    echo -e "${GREEN}Size: $(du -h "$ZIP_NAME" | cut -f1)${NC}"
else
    echo -e "${RED}✗ Failed to create ZIP!${NC}"
    exit 1
fi
