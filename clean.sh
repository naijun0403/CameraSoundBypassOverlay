#!/bin/bash

echo "🧹 Cleaning files listed in .gitignore..."

# Remove .idsig files
echo "Removing .idsig files..."
find . -name "*.idsig" -type f -delete 2>/dev/null && echo "✓ Removed .idsig files" || echo "ℹ No .idsig files found"

# Remove .DS_Store files (macOS)
echo "Removing .DS_Store files..."
find . -name ".DS_Store" -type f -delete 2>/dev/null && echo "✓ Removed .DS_Store files" || echo "ℹ No .DS_Store files found"

# Remove .iml files (IntelliJ)
echo "Removing .iml files..."
find . -name "*.iml" -type f -delete 2>/dev/null && echo "✓ Removed .iml files" || echo "ℹ No .iml files found"

# Remove .idea/ directory (IntelliJ)
if [ -d ".idea" ]; then
    echo "Removing .idea/ directory..."
    rm -rf .idea/
    echo "✓ Removed .idea/ directory"
else
    echo "ℹ No .idea/ directory found"
fi

# Remove out/ directory
if [ -d "out" ]; then
    echo "Removing out/ directory..."
    rm -rf out/
    echo "✓ Removed out/ directory"
else
    echo "ℹ No out/ directory found"
fi

# Remove APK files
echo "Removing APK files..."
if [ -f "CameraSoundOverlay.apk" ]; then
    rm -f "CameraSoundOverlay.apk"
    echo "✓ Removed CameraSoundOverlay.apk"
else
    echo "ℹ No CameraSoundOverlay.apk found"
fi

if [ -f "CameraSoundOverlay_unsigned.apk" ]; then
    rm -f "CameraSoundOverlay_unsigned.apk"
    echo "✓ Removed CameraSoundOverlay_unsigned.apk"
else
    echo "ℹ No CameraSoundOverlay_unsigned.apk found"
fi

# Remove zip files
echo "Removing zip files..."
find . -name "*.zip" -type f -delete 2>/dev/null && echo "✓ Removed zip files" || echo "ℹ No zip files found"

# Remove CameraSoundDisabler/ directory
if [ -d "CameraSoundDisabler" ]; then
    echo "Removing CameraSoundDisabler/ directory..."
    rm -rf CameraSoundDisabler/
    echo "✓ Removed CameraSoundDisabler/ directory"
else
    echo "ℹ No CameraSoundDisabler/ directory found"
fi

echo "🎉 Cleanup completed!"