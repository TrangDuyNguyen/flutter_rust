# Clean Architecture & SOLID Principles

## 📁 Cấu Trúc Thư Mục

```
lib/
├── core/                           # Core functionality
│   ├── error/
│   │   └── failures.dart          # Base Failure classes
│   └── usecases/
│       └── usecase.dart           # Base UseCase interface
│
├── features/                       # Features module
│   └── notes/
│       ├── domain/                # Domain Layer (Business Logic)
│       │   ├── entities/
│       │   │   └── note_entity.dart
│       │   ├── repositories/
│       │   │   └── note_repository.dart    # Interface
│       │   └── usecases/
│       │       ├── add_note_usecase.dart
│       │       ├── delete_note_usecase.dart
│       │       ├── get_all_notes_usecase.dart
│       │       └── initialize_database_usecase.dart
│       │
│       ├── data/                  # Data Layer (Implementation)
│       │   ├── models/
│       │   │   └── note_model.dart
│       │   ├── datasources/
│       │   │   └── note_rust_datasource.dart
│       │   └── repositories/
│       │       └── note_repository_impl.dart
│       │
│       └── presentation/          # Presentation Layer (UI)
│           ├── providers/
│           │   ├── note_providers.dart
│           │   └── note_state_provider.dart
│           ├── pages/
│           │   └── notes_page.dart
│           └── widgets/
│               ├── note_card.dart
│               └── add_note_dialog.dart
│
├── bridge_generated.dart/         # Generated Rust bridge code
└── main.dart                      # Entry point
```

---

## 🏗️ Clean Architecture Layers

### 1. **Domain Layer** (Innermost - Business Logic)
- **Entities**: Business objects thuần túy (NoteEntity)
- **Repository Interfaces**: Contracts cho data access
- **Use Cases**: Business logic cụ thể cho từng tác vụ
- **Không phụ thuộc** vào bất kỳ layer nào khác
- **Không phụ thuộc** vào framework (Flutter, Rust, etc.)

### 2. **Data Layer** (Implementation)
- **Models**: Chuyển đổi data từ external sources
- **Data Sources**: Giao tiếp với Rust backend
- **Repository Implementations**: Implement interfaces từ Domain
- **Phụ thuộc vào**: Domain layer
- **Biết về**: External APIs (Rust bridge)

### 3. **Presentation Layer** (Outermost - UI)
- **Providers**: Dependency Injection với Riverpod
- **State Management**: StateNotifier cho global state, StateProvider cho local UI state
- **Pages**: `ConsumerWidget` (StatelessWidget) cho reactive UI
- **Widgets**: Reusable UI components (StatelessWidget)
- **Phụ thuộc vào**: Domain layer (qua Use Cases)
- **Không biết về**: Data layer implementation
- **Best Practice**: Sử dụng `ConsumerWidget` thay vì `ConsumerStatefulWidget` để code gọn gàng hơn

---

## 🎯 SOLID Principles Implementation

### **S - Single Responsibility Principle**
✅ Mỗi class có 1 nhiệm vụ duy nhất:
- `GetAllNotesUseCase`: Chỉ lấy notes
- `AddNoteUseCase`: Chỉ thêm note
- `NoteRustDataSource`: Chỉ giao tiếp với Rust
- `NoteRepositoryImpl`: Chỉ chuyển đổi data và xử lý errors

### **O - Open/Closed Principle**
✅ Mở cho mở rộng, đóng cho sửa đổi:
- Muốn thêm data source mới (SQLite local)? → Tạo class implement `NoteDataSource`
- Muốn thêm use case mới? → Tạo class implement `UseCase<Type, Params>`
- Không cần sửa code hiện tại

### **L - Liskov Substitution Principle**
✅ Có thể thay thế implementations:
- `NoteRustDataSource` có thể thay bằng `NoteSQLiteDataSource`
- `NoteRepositoryImpl` có thể thay bằng implementation khác
- Code vẫn hoạt động bình thường

### **I - Interface Segregation Principle**
✅ Interfaces nhỏ, cụ thể:
- `UseCase<Type, Params>`: Chỉ có 1 method `call()`
- `NoteRepository`: Chỉ có methods liên quan đến Note operations
- `NoteDataSource`: Chỉ có methods data access

### **D - Dependency Inversion Principle**
✅ Phụ thuộc vào abstractions, không phụ thuộc vào implementations:
```dart
// ❌ BAD: Phụ thuộc vào implementation
class NotesNotifier {
  final NoteRepositoryImpl repository; // Concrete class
}

// ✅ GOOD: Phụ thuộc vào interface
class GetAllNotesUseCase {
  final NoteRepository repository; // Abstract interface
}
```

---

## 🔄 Data Flow

```
User Action (UI)
    ↓
StateNotifier (Presentation)
    ↓
UseCase (Domain)
    ↓
Repository Interface (Domain)
    ↓
Repository Implementation (Data)
    ↓
DataSource (Data)
    ↓
Rust Backend
    ↓
Return data ngược lại qua các layers
```

---

## 🚀 Ví Dụ: Thêm Note Flow

```dart
1. User nhấn "Save" button
   → AddNoteDialog._saveNote()

2. Call StateNotifier
   → notesProvider.notifier.addNote(title, content)

3. StateNotifier call UseCase
   → addNoteUseCase.call(AddNoteParams(...))

4. UseCase validate & call Repository
   → repository.addNote(title, content)

5. Repository call DataSource
   → dataSource.addNote(title, content)

6. DataSource call Rust
   → rust_api.insertNote(path, title, content)

7. Return data:
   Rust → DataSource → Repository → UseCase → StateNotifier → UI
```

---

## 🧪 Testing Strategy

### Unit Tests
- **Domain Layer**: Test use cases với mock repositories
- **Data Layer**: Test repositories với mock data sources
- **Presentation**: Test state logic với mock use cases

### Integration Tests
- Test toàn bộ flow từ UI → Rust → UI

---

## 🔧 Dependency Injection với Riverpod

```dart
// Data Source
final noteDataSourceProvider = Provider<NoteDataSource>((ref) {
  return NoteRustDataSource();
});

// Repository
final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  final dataSource = ref.watch(noteDataSourceProvider);
  return NoteRepositoryImpl(dataSource);
});

// Use Cases
final getAllNotesUseCaseProvider = Provider<GetAllNotesUseCase>((ref) {
  final repository = ref.watch(noteRepositoryProvider);
  return GetAllNotesUseCase(repository);
});
```

**Lợi ích**:
- Dễ dàng thay đổi implementations
- Dễ dàng test (inject mocks)
- Automatic dependency resolution
- Type-safe

---

## 📝 Best Practices Được Áp Dụng

1. **Separation of Concerns**: Mỗi layer có trách nhiệm riêng biệt
2. **Dependency Rule**: Dependencies chỉ trỏ vào trong (Presentation → Domain ← Data)
3. **Error Handling**: Dùng `Either<Failure, Success>` pattern
4. **Immutability**: Entities và States là immutable
5. **Type Safety**: Strong typing ở mọi layer
6. **Single Source of Truth**: State được quản lý tập trung
7. **StatelessWidget First**: Ưu tiên `ConsumerWidget` (StatelessWidget) với Riverpod
8. **Local vs Global State**: StateNotifier cho global state, StateProvider cho local UI state

---

## 🆕 Thêm Feature Mới

### Ví dụ: Thêm "Update Note" feature

1. **Domain Layer**:
   ```dart
   // use cases/update_note_usecase.dart
   class UpdateNoteUseCase implements UseCase<bool, UpdateNoteParams> { ... }
   ```

2. **Data Layer**:
   ```dart
   // datasources/note_rust_datasource.dart
   Future<bool> updateNote({required int id, ...}) { ... }
   
   // repositories/note_repository_impl.dart
   @override
   Future<Either<Failure, bool>> updateNote(...) { ... }
   ```

3. **Presentation Layer**:
   ```dart
   // providers/note_state_provider.dart
   Future<bool> updateNote(...) { ... }
   
   // widgets/edit_note_dialog.dart
   class EditNoteDialog extends ConsumerWidget { ... }
   ```

4. **Rust Backend**:
   ```rust
   // rust/src/api.rs
   #[frb]
   pub fn update_note(path: String, id: i64, ...) -> bool { ... }
   ```

---

## 🎓 Tài Liệu Tham Khảo

- Clean Architecture: Robert C. Martin
- SOLID Principles: Robert C. Martin
- Riverpod Documentation: https://riverpod.dev
- Flutter Rust Bridge: https://github.com/fzyzcjy/flutter_rust_bridge

