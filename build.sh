#!/bin/bash
# Build script for Brewlet using Swift Package Manager

set -e

echo "🍺 Building Brewlet..."
swift build --configuration release

echo "✅ Brewlet built successfully!"
echo "📦 Executable location: .build/release/Brewlet"

# Create an app bundle for easier distribution (optional)
if [[ "$1" == "--bundle" ]]; then
    echo "📱 Creating app bundle..."
    
    BUNDLE_DIR="Brewlet.app"
    CONTENTS_DIR="$BUNDLE_DIR/Contents"
    MACOS_DIR="$CONTENTS_DIR/MacOS"
    RESOURCES_DIR="$CONTENTS_DIR/Resources"
    
    # Clean up any existing bundle
    rm -rf "$BUNDLE_DIR"
    
    # Create bundle structure
    mkdir -p "$MACOS_DIR"
    mkdir -p "$RESOURCES_DIR"
    
    # Copy executable
    cp .build/release/Brewlet "$MACOS_DIR/"
    
    # Copy Info.plist
    cp Info.plist "$CONTENTS_DIR/"
    
    # Copy entitlements (for signing later)
    cp BrewLet.entitlements "$RESOURCES_DIR/"
    
    # Copy resources
    if [[ -d "Sources/Brewlet/Resources/Assets.xcassets" ]]; then
        cp -r Sources/Brewlet/Resources/Assets.xcassets "$RESOURCES_DIR/"
    fi
    
    echo "✅ App bundle created: $BUNDLE_DIR"
    echo "🚀 You can run it with: open $BUNDLE_DIR"
fi