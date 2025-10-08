#!/bin/bash
set -e

echo "🔄 Updating Rust API..."
echo ""

# Step 1: Generate bridge code
echo "📝 Step 1: Generating bridge code..."
cd rust
flutter_rust_bridge_codegen generate
cd ..
echo "✅ Bridge code generated"
echo ""

# Step 2: Build Rust library for Android
echo "🔨 Step 2: Building Rust library for Android..."
cd rust

# Check if release or debug build
if [ "$1" = "debug" ]; then
    echo "Building debug version (faster)..."
    cargo ndk -t arm64-v8a -o ../android/app/src/main/jniLibs build
else
    echo "Building release version (optimized)..."
    cargo ndk -t arm64-v8a -t armeabi-v7a -o ../android/app/src/main/jniLibs build --release
fi

cd ..
echo "✅ Rust library built"
echo ""

# Step 3: Show summary
echo "📊 Summary:"
ls -lh android/app/src/main/jniLibs/*/librust.so 2>/dev/null || echo "No libraries found"
echo ""

echo "✅ Update complete!"
echo ""
echo "📱 Next steps:"
echo "   1. Run: flutter run"
echo "   2. Or hot restart in your IDE (Shift + R)"
echo ""

