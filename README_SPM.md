# Brewlet - Swift Package Manager Build

This project has been converted from Xcode build system to Swift Package Manager (SPM).

## Building

### Using Swift Package Manager directly:
```bash
# Debug build
swift build

# Release build
swift build --configuration release
```

### Using convenience script:
```bash
# Regular build
./build.sh

# Build with app bundle creation
./build.sh --bundle
```

## Running

### Using Swift Package Manager directly:
```bash
# Debug mode
swift run

# Release mode
swift run --configuration release
```

### Using convenience script:
```bash
# Debug mode
./run.sh

# Release mode
./run.sh --release
```

## Project Structure

```
Brewlet/
├── Package.swift              # SPM manifest
├── Sources/
│   └── Brewlet/              # Main source files
│       ├── *.swift           # Swift source files
│       └── Resources/        # App resources
│           └── Assets.xcassets
├── Info.plist               # App bundle info
├── BrewLet.entitlements     # App entitlements
├── build.sh                 # Build convenience script
├── run.sh                   # Run convenience script
└── README_SPM.md           # This file
```

## Requirements

- macOS 14.0 or later
- Swift 5.4 or later
- Xcode Command Line Tools

## Notes

- The minimum deployment target is macOS 14.0 due to modern SwiftUI features used (MenuBarExtra, onChange with new syntax, etc.)
- Resources are automatically bundled when using `swift run`
- For distribution, use `./build.sh --bundle` to create a proper .app bundle
- The original Xcode project files are preserved but no longer needed for building