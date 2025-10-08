# ⚡ Quick Fix - "librust.so not found"

## ❌ Lỗi
```
Failed to load dynamic library 'librust.so': dlopen failed: library "librust.so" not found
```

## ✅ Giải Pháp

### 1. Cài Đặt Tools (Chỉ cần 1 lần)

```bash
# Cài cargo-ndk
cargo install cargo-ndk

# Thêm Android targets
rustup target add aarch64-linux-android armv7-linux-androideabi
```

### 2. Build Rust Library Cho Android

```bash
# Tạo thư mục jniLibs
mkdir -p android/app/src/main/jniLibs

# Build Rust library
cd rust
cargo ndk -t arm64-v8a -t armeabi-v7a -o ../android/app/src/main/jniLibs build --release
cd ..
```

### 3. Chạy Lại App

```bash
flutter run
```

---

## 🔄 Workflow Hàng Ngày

### Khi Sửa Code Rust:

```bash
# 1. Generate bridge code (nếu thay đổi API)
cd rust && flutter_rust_bridge_codegen generate && cd ..

# 2. Rebuild Rust library
cd rust && cargo ndk -t arm64-v8a -o ../android/app/src/main/jniLibs build --release && cd ..

# 3. Hot restart Flutter app
flutter run
```

---

## 📁 Kết Quả

Sau khi build, bạn sẽ có:

```
android/app/src/main/jniLibs/
├── arm64-v8a/
│   └── librust.so        # ~3 MB (release)
└── armeabi-v7a/
    └── librust.so        # ~2.5 MB (release)
```

---

## 🚀 Build Scripts

### build_android.sh
```bash
#!/bin/bash
set -e

echo "🔨 Building Rust library for Android..."
cd rust
cargo ndk -t arm64-v8a -t armeabi-v7a -o ../android/app/src/main/jniLibs build --release
cd ..

echo "✅ Build complete!"
echo "📱 Run: flutter run"
```

### Sử dụng:
```bash
chmod +x build_android.sh
./build_android.sh
```

---

## 💡 Tips

### Debug Build (Nhanh hơn)
```bash
# Bỏ --release để build nhanh hơn (cho development)
cargo ndk -t arm64-v8a -o ../android/app/src/main/jniLibs build
```

### Release Build (Production)
```bash
# Dùng --release cho production (optimized, file nhỏ hơn)
cargo ndk -t arm64-v8a -t armeabi-v7a -o ../android/app/src/main/jniLibs build --release
```

### Chỉ Build 1 Architecture
```bash
# Nhanh hơn cho testing (chỉ arm64)
cargo ndk -t arm64-v8a -o ../android/app/src/main/jniLibs build
```

---

## 🐛 Common Issues

### 1. "cargo-ndk not found"
```bash
cargo install cargo-ndk
```

### 2. "target not found"
```bash
rustup target add aarch64-linux-android armv7-linux-androideabi
```

### 3. "NDK not found"
```bash
# Set ANDROID_NDK_HOME
export ANDROID_NDK_HOME=$HOME/Library/Android/sdk/ndk/27.2.12479018

# Hoặc cài NDK qua Android Studio:
# Tools → SDK Manager → SDK Tools → NDK (Side by side)
```

### 4. App vẫn crash
```bash
# Clean và rebuild
flutter clean
cd rust && cargo clean && cd ..
./build_android.sh
flutter run
```

---

## ✅ Done!

Giờ app sẽ chạy bình thường! 🎉

Để kiểm tra:
```bash
flutter run
```

Thêm note và test SQLite integration! 📝

