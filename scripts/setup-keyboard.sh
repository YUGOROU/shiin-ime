#!/bin/bash
set -e

UDID="$1"

cd ios

# Find and install the built app
APP_PATH=$(find ./DerivedData -name "ShiinIMEApp.app" -type d | head -1)
echo "App path: $APP_PATH"
xcrun simctl install "$UDID" "$APP_PATH"
sleep 3

# Enable the Shiin IME keyboard via simulator preferences
PREFS_DIR="$HOME/Library/Developer/CoreSimulator/Devices/$UDID/data/Library/Preferences"
mkdir -p "$PREFS_DIR"
PLIST="$PREFS_DIR/com.apple.Preferences.plist"

# Create plist if it doesn't exist
if [ ! -f "$PLIST" ]; then
    printf '<?xml version="1.0" encoding="UTF-8"?>\n<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">\n<plist version="1.0">\n<dict/>\n</plist>\n' > "$PLIST"
fi

# Add Shiin IME keyboard to AppleKeyboards array
/usr/libexec/PlistBuddy -c "Add :AppleKeyboards array" "$PLIST" 2>/dev/null || true
/usr/libexec/PlistBuddy -c "Add :AppleKeyboards:0 string 'com.yugoito.shiinime.keyboard@sw=QWERTY;hw=Automatic'" "$PLIST" 2>/dev/null || \
/usr/libexec/PlistBuddy -c "Set :AppleKeyboards:0 'com.yugoito.shiinime.keyboard@sw=QWERTY;hw=Automatic'" "$PLIST" 2>/dev/null || true

echo "Keyboard preferences written to $PLIST"
cat "$PLIST"

# Also try simctl spawn approach
xcrun simctl spawn "$UDID" defaults write com.apple.Preferences AppleKeyboards -array \
    "com.yugoito.shiinime.keyboard@sw=QWERTY;hw=Automatic" 2>&1 || true

# Shutdown and reboot to apply preferences
xcrun simctl shutdown "$UDID" || true
sleep 3
xcrun simctl boot "$UDID" || true
sleep 5
xcrun simctl bootstatus "$UDID" -b
sleep 3

echo "Keyboard setup complete"
