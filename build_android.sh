#!/bin/bash
set -e

echo "🔨 Building Rust library for Android..."

# Create jniLibs directory if it doesn't exist
mkdir -p android/app/src/main/jniLibs

# Build Rust library for Android
cd rust
cargo ndk -t arm64-v8a -t armeabi-v7a -o ../android/app/src/main/jniLibs build --release
cd ..

echo ""
echo "✅ Build complete!"
echo ""
echo "📁 Libraries:"
ls -lh android/app/src/main/jniLibs/*/librust.so
echo ""
echo "📱 Run: flutter run"

