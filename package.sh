#!/bin/bash

APP_NAME="Pomo Duck"
BUILD_PATH=".build/release"
APP_BUNDLE="${APP_NAME}.app"
BINARY_NAME="DuckPomodoro"
RESOURCE_BUNDLE_NAME="DuckPomodoro_DuckPomodoro.bundle"

# 1. Create Structure
echo "Creating ${APP_BUNDLE}..."
rm -rf "${APP_BUNDLE}"
mkdir -p "${APP_BUNDLE}/Contents/MacOS"
mkdir -p "${APP_BUNDLE}/Contents/Resources"

# 2. Copy Binary
echo "Copying binary..."
cp "${BUILD_PATH}/${BINARY_NAME}" "${APP_BUNDLE}/Contents/MacOS/"

# 3. Copy Resources
echo "Copying resources..."
# Copy specific files flatly to Contents/Resources to avoid SPM bundle dependency issues
cp Sources/Resources/duck.gif "${APP_BUNDLE}/Contents/Resources/"
cp Sources/Resources/duck_static.png "${APP_BUNDLE}/Contents/Resources/"
cp Sources/Resources/BoldPixels.ttf "${APP_BUNDLE}/Contents/Resources/"
# icon.png is used for generation, handled below.
# But we might need it for status bar if we load it from bundle.
cp Sources/Resources/icon.png "${APP_BUNDLE}/Contents/Resources/"

# 3.5 Generate App Icon
echo "Generating App Icon..."
mkdir -p AppIcon.iconset
SRC_ICON="Sources/Resources/icon.png"

# 3.5 Generate App Icon
echo "Generating App Icon..."
mkdir -p AppIcon.iconset

# Use Swift script to reliably generate square white-bg icon
swift IconGen.swift

# Generate sizes from the square base (icon_base.png created by Swift script)
sips -z 16 16     icon_base.png --out AppIcon.iconset/icon_16x16.png
sips -z 32 32     icon_base.png --out AppIcon.iconset/icon_16x16@2x.png
sips -z 32 32     icon_base.png --out AppIcon.iconset/icon_32x32.png
sips -z 64 64     icon_base.png --out AppIcon.iconset/icon_32x32@2x.png
sips -z 128 128   icon_base.png --out AppIcon.iconset/icon_128x128.png
sips -z 256 256   icon_base.png --out AppIcon.iconset/icon_128x128@2x.png
sips -z 256 256   icon_base.png --out AppIcon.iconset/icon_256x256.png
sips -z 512 512   icon_base.png --out AppIcon.iconset/icon_256x256@2x.png
sips -z 512 512   icon_base.png --out AppIcon.iconset/icon_512x512.png
sips -z 1024 1024 icon_base.png --out AppIcon.iconset/icon_512x512@2x.png

# Convert to icns
iconutil -c icns AppIcon.iconset
cp AppIcon.icns "${APP_BUNDLE}/Contents/Resources/"

# Cleanup
rm -rf AppIcon.iconset icon_base.png

# 4. Create Info.plist
echo "Creating Info.plist..."
cat <<EOF > "${APP_BUNDLE}/Contents/Info.plist"
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>${BINARY_NAME}</string>
    <key>CFBundleIdentifier</key>
    <string>com.example.${APP_NAME}</string>
    <key>CFBundleName</key>
    <string>${APP_NAME}</string>
    <key>CFBundleDisplayName</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSUIElement</key>
    <true/> <!-- Hides from Dock -->
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
</dict>
</plist>
EOF

# 5. Finalize Permissions and Sign
echo "Finalizing permissions and signing..."
chmod +x "${APP_BUNDLE}/Contents/MacOS/${BINARY_NAME}"
codesign --force --deep --sign - "${APP_BUNDLE}"

echo "Packaging complete: ${APP_BUNDLE}"
