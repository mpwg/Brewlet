#!/bin/bash
# Run script for Brewlet using Swift Package Manager

set -e

echo "🍺 Running Brewlet..."

# Check if we should run in debug or release mode
if [[ "$1" == "--release" ]]; then
    echo "🚀 Running in release mode..."
    swift run --configuration release
else
    echo "🐛 Running in debug mode..."
    swift run
fi