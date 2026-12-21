#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="TapCat"
BUILD_DIR="$ROOT_DIR/build"
APP_BUNDLE="$BUILD_DIR/${APP_NAME}.app"
CONTENTS="$APP_BUNDLE/Contents"
MACOS_DIR="$CONTENTS/MacOS"
RESOURCES_DIR="$CONTENTS/Resources"

echo "🔨 Building ${APP_NAME} (release)..."
cd "$ROOT_DIR"
SWIFT_FLAGS="${SWIFT_BUILD_FLAGS:-}"
if ! swift build -c release $SWIFT_FLAGS; then
    echo "ℹ️  Retrying swift build with --disable-sandbox..."
    SWIFT_FLAGS="--disable-sandbox"
    swift build -c release $SWIFT_FLAGS
fi

BIN_PATH="$(swift build -c release $SWIFT_FLAGS --show-bin-path)/${APP_NAME}"
if [[ ! -f "$BIN_PATH" ]]; then
    echo "❌ Binary not found at $BIN_PATH"
    exit 1
fi

echo "📦 Assembling ${APP_NAME}.app..."
rm -rf "$APP_BUNDLE"
mkdir -p "$MACOS_DIR" "$RESOURCES_DIR"
cp "$BIN_PATH" "$MACOS_DIR/$APP_NAME"
chmod +x "$MACOS_DIR/$APP_NAME"

# Generate AppIcon.icns directly in Swift (multi-resolution PNG ICNS)
echo "🎨 Generating AppIcon.icns..."
swift "$ROOT_DIR/scripts/generate_icon.swift" "$RESOURCES_DIR/AppIcon.icns"

cat > "$CONTENTS/Info.plist" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key>
    <string>zh_CN</string>
    <key>CFBundleExecutable</key>
    <string>${APP_NAME}</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleIdentifier</key>
    <string>com.heiyunxi.TapCat</string>
    <key>CFBundleInfoDictionaryVersion</key>
    <string>6.0</string>
    <key>CFBundleName</key>
    <string>${APP_NAME}</string>
    <key>CFBundleDisplayName</key>
    <string>TapCat</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>14.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSInputMonitoringUsageDescription</key>
    <string>TapCat 仅监听键盘与鼠标事件频率及键区位置来驱动小猫动画与计数，绝不读取或保存任何输入字符。</string>
</dict>
</plist>
EOF

echo "✍️  Ad-hoc signing ${APP_NAME}.app..."
codesign --force --deep --sign - "$APP_BUNDLE" >/dev/null 2>&1 || true

APP_SIZE="$(du -sh "$APP_BUNDLE" | awk '{print $1}')"
echo "✅ Done! Built $APP_BUNDLE ($APP_SIZE)"
echo "👉 Run: open \"$APP_BUNDLE\""
