# 🔄 Workflow Khi Update Rust API

## 📝 Khi Thay Đổi Rust Code

### **Bước 1: Sửa Rust Code**
```bash
# Ví dụ: Thêm/sửa function trong rust/src/api.rs
vim rust/src/api.rs
```

### **Bước 2: Regenerate Bridge Code**
```bash
cd rust
flutter_rust_bridge_codegen generate
cd ..
```

### **Bước 3: Rebuild Rust Library**

#### Android:
```bash
cd rust
cargo ndk -t arm64-v8a -t armeabi-v7a -o ../android/app/src/main/jniLibs build --release
cd ..
```

#### iOS (macOS):
```bash
cd rust
cargo build --release --target aarch64-apple-ios
cd ..
```

### **Bước 4: Hot Restart Flutter**
```bash
# Trong Flutter app đang chạy, nhấn:
# R (shift + R) - Hot restart
# Hoặc:
flutter run
```

---

## ⚡ Quick Commands

### **Full Update (Tất cả bước)**
```bash
# 1. Generate bridge code
cd rust && flutter_rust_bridge_codegen generate && cd ..

# 2. Build for Android
cd rust && cargo ndk -t arm64-v8a -t armeabi-v7a -o ../android/app/src/main/jniLibs build --release && cd ..

# 3. Run app
flutter run
```

### **Script Tự Động**
```bash
# Sử dụng script đã tạo
./update_api.sh
```

---

## 📋 Checklist

- [ ] ✏️  Sửa Rust code trong `rust/src/api.rs`
- [ ] 🔄 Generate bridge: `flutter_rust_bridge_codegen generate`
- [ ] 🔨 Build Rust library: `cargo ndk ...`
- [ ] 📱 Hot restart Flutter app
- [ ] ✅ Test functionality

---

## 🎯 Ví Dụ: Thêm Function Mới

### 1. Thêm vào `rust/src/api.rs`:
```rust
#[frb]
pub fn update_note(
    path: String, 
    id: i64,
    title: String, 
    content: String
) -> bool {
    let _lock = DB_MUTEX.lock().unwrap();
    let conn = open_connection(&path).unwrap();
    
    let updated = conn.execute(
        "UPDATE notes SET title = ?1, content = ?2 WHERE id = ?3",
        params![title, content, id],
    ).unwrap();
    
    updated > 0
}
```

### 2. Generate bridge:
```bash
cd rust && flutter_rust_bridge_codegen generate && cd ..
```

### 3. Build:
```bash
cd rust && cargo ndk -t arm64-v8a -t armeabi-v7a -o ../android/app/src/main/jniLibs build --release && cd ..
```

### 4. Sử dụng trong Dart:
```dart
// Tự động có trong lib/bridge_generated.dart/api.dart
final success = await updateNote(
  path: dbPath,
  id: noteId,
  title: "New Title",
  content: "New Content",
);
```

---

## 🚀 Development vs Production

### **Development (Debug Build - Nhanh hơn)**
```bash
# Build nhanh cho testing
cd rust && cargo ndk -t arm64-v8a -o ../android/app/src/main/jniLibs build && cd ..
```

### **Production (Release Build - Optimized)**
```bash
# Build optimized cho release
cd rust && cargo ndk -t arm64-v8a -t armeabi-v7a -o ../android/app/src/main/jniLibs build --release && cd ..
```

---

## 🛠️ Troubleshooting

### Lỗi: "Method not found"
**Nguyên nhân**: Chưa generate bridge code sau khi thêm function mới  
**Fix**: 
```bash
cd rust && flutter_rust_bridge_codegen generate && cd ..
```

### Lỗi: "Function signature mismatch"
**Nguyên nhân**: Generated code cũ không match với Rust code mới  
**Fix**: 
```bash
# Clean và regenerate
rm lib/bridge_generated.dart -rf
cd rust && flutter_rust_bridge_codegen generate && cd ..
```

### Lỗi: "Library not updated"
**Nguyên nhân**: Chưa rebuild Rust library  
**Fix**: 
```bash
cd rust && cargo clean && cargo ndk -t arm64-v8a -t armeabi-v7a -o ../android/app/src/main/jniLibs build --release && cd ..
```

---

## 📚 Các Thay Đổi Thường Gặp

### ✅ Chỉ thêm function mới
```bash
cd rust && flutter_rust_bridge_codegen generate && cd ..
cd rust && cargo ndk -t arm64-v8a -o ../android/app/src/main/jniLibs build && cd ..
flutter run
```

### ✅ Sửa logic bên trong function (không đổi signature)
```bash
# Không cần regenerate bridge, chỉ rebuild
cd rust && cargo ndk -t arm64-v8a -o ../android/app/src/main/jniLibs build && cd ..
flutter run
```

### ✅ Thêm/sửa struct
```bash
cd rust && flutter_rust_bridge_codegen generate && cd ..
cd rust && cargo ndk -t arm64-v8a -o ../android/app/src/main/jniLibs build && cd ..
flutter run
```

### ✅ Thay đổi dependencies trong Cargo.toml
```bash
cd rust && cargo update && cd ..
cd rust && cargo ndk -t arm64-v8a -o ../android/app/src/main/jniLibs build --release && cd ..
flutter run
```

---

## 🎨 Best Practices

1. **Luôn test sau khi update**: Chạy `flutter run` và test function mới
2. **Commit generated code**: Commit cả `lib/bridge_generated.dart/` và `.so` files
3. **Document API changes**: Update `rust/src/api.rs` với comments rõ ràng
4. **Version bump**: Tăng version trong `Cargo.toml` khi có breaking changes
5. **CI/CD**: Tự động generate và build trong pipeline

---

## 🔗 Related Files

- `rust/src/api.rs` - Rust API definitions
- `lib/bridge_generated.dart/` - Generated Dart code
- `android/app/src/main/jniLibs/` - Compiled libraries
- `rust/flutter_rust_bridge.yaml` - Codegen config

