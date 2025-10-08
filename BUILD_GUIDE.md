# 🔨 Build Guide - Flutter Rust Bridge

## 🚀 Quick Start

### 1️⃣ **Cài Đặt Tools**

```bash
# Cài đặt cargo-ndk cho Android builds
cargo install cargo-ndk

# Thêm Android targets
rustup target add aarch64-linux-android armv7-linux-androideabi x86_64-linux-android i686-linux-android

# Cài đặt iOS targets (cho macOS)
rustup target add aarch64-apple-ios x86_64-apple-ios aarch64-apple-ios-sim
```

---

### 2️⃣ **Build Rust Library**

#### **Android**
```bash
cd rust
cargo ndk -t arm64-v8a -t armeabi-v7a -o ../android/app/src/main/jniLibs build --release
```

#### **iOS** (trên macOS)
```bash
cd rust
cargo build --release --target aarch64-apple-ios
cargo build --release --target x86_64-apple-ios
cargo build --release --target aarch64-apple-ios-sim
```

#### **macOS**
```bash
cd rust
cargo build --release
cp target/release/librust.dylib ../macos/Runner/
```

---

### 3️⃣ **Generate Bridge Code**

```bash
cd rust
flutter_rust_bridge_codegen generate
```

---

### 4️⃣ **Run Flutter App**

```bash
flutter run
```

---

## 📁 Cấu Trúc Thư Mục Sau Build

```
android/app/src/main/jniLibs/
├── arm64-v8a/
│   └── librust.so        # 64-bit ARM
└── armeabi-v7a/
    └── librust.so        # 32-bit ARM

ios/Runner/
└── bridge_generated.h    # C header for iOS

macos/Runner/
├── librust.dylib         # macOS library
└── bridge_generated.h    # C header for macOS
```

---

## 🔄 Development Workflow

### Khi Thay Đổi Rust Code:

1. **Sửa code Rust** (rust/src/api.rs)
2. **Regenerate bridge code**:
   ```bash
   cd rust && flutter_rust_bridge_codegen generate
   ```
3. **Rebuild Rust library**:
   ```bash
   # Android
   cargo ndk -t arm64-v8a -t armeabi-v7a -o ../android/app/src/main/jniLibs build --release
   
   # hoặc debug build (nhanh hơn)
   cargo ndk -t arm64-v8a -t armeabi-v7a -o ../android/app/src/main/jniLibs build
   ```
4. **Hot restart** Flutter app (Shift + R)

---

## 🛠️ Scripts Tiện Ích

### **Makefile.toml** (sử dụng cargo-make)

```bash
# Cài đặt cargo-make
cargo install cargo-make

# Build cho Android
cargo make build-android

# Build cho iOS
cargo make build-ios

# Build cho macOS
cargo make build-macos
```

### **Shell Scripts**

#### build_android.sh
```bash
#!/bin/bash
cd rust
cargo ndk -t arm64-v8a -t armeabi-v7a -o ../android/app/src/main/jniLibs build --release
cd ..
flutter pub get
```

#### build_all.sh
```bash
#!/bin/bash
set -e

# Generate bridge code
cd rust
flutter_rust_bridge_codegen generate

# Build for Android
cargo ndk -t arm64-v8a -t armeabi-v7a -o ../android/app/src/main/jniLibs build --release

# Build for iOS (macOS only)
if [[ "$OSTYPE" == "darwin"* ]]; then
  cargo build --release --target aarch64-apple-ios
  cargo build --release --target aarch64-apple-ios-sim
fi

cd ..
flutter pub get
```

---

## ⚙️ Android NDK Setup

### Kiểm Tra NDK
```bash
# Kiểm tra ANDROID_NDK_HOME
echo $ANDROID_NDK_HOME

# Nếu chưa set, thêm vào ~/.zshrc hoặc ~/.bashrc:
export ANDROID_NDK_HOME=$HOME/Library/Android/sdk/ndk/27.2.12479018
```

### Cài Đặt NDK qua Android Studio
1. Mở Android Studio
2. Tools → SDK Manager
3. SDK Tools tab
4. ✅ Check "NDK (Side by side)"
5. Click Apply

---

## 🐛 Troubleshooting

### Lỗi: "library librust.so not found"
**Giải pháp**: Build Rust library trước khi chạy app
```bash
cd rust
cargo ndk -t arm64-v8a -t armeabi-v7a -o ../android/app/src/main/jniLibs build --release
```

### Lỗi: "cargo-ndk not found"
**Giải pháp**: Cài đặt cargo-ndk
```bash
cargo install cargo-ndk
```

### Lỗi: "Android NDK not found"
**Giải pháp**: Set ANDROID_NDK_HOME
```bash
export ANDROID_NDK_HOME=$HOME/Library/Android/sdk/ndk/27.2.12479018
```

### Build Quá Lâu?
**Giải pháp**: Sử dụng debug build thay vì release
```bash
# Debug build (nhanh hơn, file lớn hơn)
cargo ndk -t arm64-v8a -o ../android/app/src/main/jniLibs build

# Release build (chậm hơn, file nhỏ hơn, optimized)
cargo ndk -t arm64-v8a -o ../android/app/src/main/jniLibs build --release
```

---

## 📊 File Sizes

| Build Type | arm64-v8a | armeabi-v7a |
|-----------|-----------|-------------|
| Debug     | ~15 MB    | ~14 MB      |
| Release   | ~3 MB     | ~2.5 MB     |

---

## 🔧 CI/CD Integration

### GitHub Actions Example

```yaml
name: Build

on: [push]

jobs:
  build:
    runs-on: macos-latest
    
    steps:
      - uses: actions/checkout@v3
      
      - name: Setup Flutter
        uses: subosito/flutter-action@v2
        
      - name: Setup Rust
        uses: actions-rs/toolchain@v1
        with:
          toolchain: stable
          
      - name: Install cargo-ndk
        run: cargo install cargo-ndk
        
      - name: Add Android targets
        run: |
          rustup target add aarch64-linux-android
          rustup target add armv7-linux-androideabi
          
      - name: Build Rust
        run: |
          cd rust
          cargo ndk -t arm64-v8a -t armeabi-v7a -o ../android/app/src/main/jniLibs build --release
          
      - name: Build Flutter APK
        run: flutter build apk --release
```

---

## 📝 Best Practices

1. **Luôn commit jniLibs**: Thêm `.so` files vào git để team members khác không cần build Rust
2. **Use Release builds cho production**: Nhỏ hơn, nhanh hơn
3. **Cache Rust builds trong CI**: Giảm thời gian build
4. **Test trên nhiều architectures**: arm64-v8a, armeabi-v7a, x86_64
5. **Update bridge code khi thay đổi API**: Chạy codegen sau mỗi thay đổi Rust

---

## 🎯 Next Steps

- [ ] Setup automated builds với GitHub Actions
- [ ] Add unit tests cho Rust code
- [ ] Optimize release build size
- [ ] Add more Rust functions
- [ ] Document API changes

