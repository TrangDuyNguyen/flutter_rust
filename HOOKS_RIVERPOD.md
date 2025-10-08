# 🪝 Flutter Hooks + Riverpod Integration

## 📦 Dependencies

```yaml
dependencies:
  hooks_riverpod: ^2.6.1    # Kết hợp Hooks + Riverpod
  flutter_hooks: ^0.21.2    # Flutter Hooks
```

---

## 🏗️ Architecture với Hooks + Riverpod

```
lib/features/notes/presentation/
├── controllers/              # 🎮 Controller Layer (Business Logic)
│   ├── notes_controller.dart
│   └── add_note_controller.dart
├── providers/               # 📦 Providers (DI & State)
│   ├── note_providers.dart
│   ├── note_state_provider.dart
│   └── dialog_state_provider.dart
├── pages/                   # 📱 Pages (UI)
│   └── notes_page.dart
└── widgets/                 # 🧩 Widgets (Reusable UI)
    ├── note_card.dart
    └── add_note_dialog.dart
```

---

## 🎯 Controller Pattern

### 1. **NotesController** - Main Controller

```dart
class NotesController {
  final Ref ref;
  NotesController(this.ref);

  // Getters for state
  NotesState get state => ref.read(notesProvider);
  
  // Business methods
  Future<void> initialize() async { ... }
  Future<void> refresh() async { ... }
  Future<bool> addNote({required String title, content}) async { ... }
  
  // Validation
  String? validateTitle(String? value) { ... }
  
  // Computed properties
  bool get hasNotes => state.notes.isNotEmpty;
  bool get isLoading => state.isLoading;
}

// Provider
final notesControllerProvider = Provider<NotesController>((ref) {
  return NotesController(ref);
});
```

**Lợi ích**:
- ✅ Tách biệt logic khỏi UI
- ✅ Dễ test (mock ref)
- ✅ Reusable giữa các widgets
- ✅ Single Responsibility

### 2. **AddNoteController** - Dialog Controller

```dart
class AddNoteController {
  final Ref ref;
  AddNoteController(this.ref);
  
  Future<bool> saveNote({required String title, content}) async {
    // Validate
    // Set loading
    // Call use case
    // Return result
  }
}

// Auto dispose khi dialog đóng
final addNoteControllerProvider = Provider.autoDispose<AddNoteController>((ref) {
  return AddNoteController(ref);
});
```

---

## 🪝 Flutter Hooks Usage

### 1. **HookConsumerWidget** - Thay thế ConsumerWidget

```dart
class NotesPage extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(notesControllerProvider);
    
    // ... hooks here
  }
}
```

### 2. **useEffect** - Side Effects (initState replacement)

```dart
// Chạy 1 lần khi mount
useEffect(() {
  if (!notesState.isInitialized && !notesState.isLoading) {
    Future.microtask(() => controller.initialize());
  }
  return null; // No cleanup
}, const []); // Empty deps = run once
```

**Equivalent với**:
```dart
@override
void initState() {
  super.initState();
  WidgetsBinding.instance.addPostFrameCallback((_) {
    controller.initialize();
  });
}
```

### 3. **useTextEditingController** - TextEditingController Hook

```dart
// Auto dispose khi widget unmount
final titleController = useTextEditingController();
final contentController = useTextEditingController();

// Không cần dispose() thủ công!
```

**Equivalent với**:
```dart
late TextEditingController titleController;

@override
void initState() {
  super.initState();
  titleController = TextEditingController();
}

@override
void dispose() {
  titleController.dispose();
  super.dispose();
}
```

### 4. **useMemoized** - Memoization

```dart
// Chỉ tạo 1 lần, cache giữa các rebuild
final formKey = useMemoized(() => GlobalKey<FormState>());
```

### 5. **useState** - Local State Hook

```dart
final counter = useState(0);

// Read: counter.value
// Write: counter.value = 1
```

### 6. **useEffect with Cleanup**

```dart
useEffect(() {
  // Setup
  final subscription = stream.listen(...);
  
  // Cleanup function
  return () {
    subscription.cancel();
  };
}, [dependency]);
```

---

## 🔄 Data Flow với Controller Pattern

```
User Action (UI)
    ↓
Controller method
    ↓
StateNotifier (via ref)
    ↓
Use Case
    ↓
Repository
    ↓
Data Source
    ↓
Rust Backend
    ↓
State update → UI rebuild
```

---

## 📊 So Sánh Patterns

### Before (ConsumerWidget only):
```dart
class NotesPage extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesState = ref.watch(notesProvider);
    
    // Logic trực tiếp trong UI
    ref.listen(notesProvider, (prev, next) {
      if (prev == null && !next.isInitialized) {
        ref.read(notesProvider.notifier).initializeDatabase();
      }
    });
    
    return Scaffold(
      body: ...,
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Logic ở đây
          await ref.read(notesProvider.notifier).loadNotes();
        },
      ),
    );
  }
}
```

### After (HookConsumerWidget + Controller):
```dart
class NotesPage extends HookConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(notesControllerProvider);
    
    // Hooks cho lifecycle
    useEffect(() {
      controller.initialize();
      return null;
    }, const []);
    
    return Scaffold(
      body: ...,
      floatingActionButton: FloatingActionButton(
        onPressed: controller.refresh, // Clean & simple
      ),
    );
  }
}
```

---

## 🎨 Hooks Examples

### Example 1: Animation với useAnimationController
```dart
final animationController = useAnimationController(
  duration: const Duration(milliseconds: 300),
);

useEffect(() {
  animationController.forward();
  return null;
}, []);
```

### Example 2: Scroll Controller
```dart
final scrollController = useScrollController();

useEffect(() {
  void onScroll() {
    if (scrollController.position.pixels >= 
        scrollController.position.maxScrollExtent) {
      controller.loadMore();
    }
  }
  
  scrollController.addListener(onScroll);
  return () => scrollController.removeListener(onScroll);
}, []);
```

### Example 3: FocusNode
```dart
final focusNode = useFocusNode();

useEffect(() {
  focusNode.requestFocus();
  return null;
}, []);
```

---

## ✅ Best Practices

### 1. Controller Responsibilities
- ✅ **DO**: Business logic, validation, state management
- ❌ **DON'T**: UI building, direct widget manipulation

### 2. Hook Rules
- ✅ Chỉ gọi hooks trong `build()` method
- ✅ Gọi hooks theo thứ tự nhất quán (không dùng trong if/for)
- ✅ Dùng `useEffect` cho side effects, không dùng trong `build` body
- ❌ Không gọi hooks conditionally

### 3. Provider Scope
```dart
// Global controller
final notesControllerProvider = Provider<NotesController>(...);

// Auto dispose cho local/temporary
final addNoteControllerProvider = Provider.autoDispose<AddNoteController>(...);
```

### 4. State Organization
- **Global State**: StateNotifier + Provider (notes list, user auth)
- **Local UI State**: StateProvider.autoDispose (dialog loading, form state)
- **Ephemeral State**: useState hook (counter, toggle)

---

## 🧪 Testing với Hooks + Controller

```dart
test('NotesController loads notes', () async {
  final container = ProviderContainer();
  final controller = container.read(notesControllerProvider);
  
  await controller.initialize();
  
  expect(controller.hasNotes, isTrue);
});
```

---

## 📝 Migration Checklist

- [x] Install `hooks_riverpod` và `flutter_hooks`
- [x] Tạo Controllers layer
- [x] Convert `ConsumerWidget` → `HookConsumerWidget`
- [x] Replace `initState` với `useEffect`
- [x] Replace `TextEditingController` với `useTextEditingController`
- [x] Tách logic từ UI sang Controllers
- [x] Update imports: `flutter_riverpod` → `hooks_riverpod`

---

## 🚀 Kết Quả

**Trước**:
- Nhiều boilerplate (State class, initState, dispose)
- Logic lẫn lộn trong UI
- Khó test

**Sau**:
- ✅ Gọn gàng với Hooks
- ✅ Logic tách biệt trong Controllers
- ✅ Dễ test và maintain
- ✅ Auto dispose resources
- ✅ Type-safe và reactive

---

## 📚 Tài Liệu

- **Flutter Hooks**: https://pub.dev/packages/flutter_hooks
- **Hooks Riverpod**: https://pub.dev/packages/hooks_riverpod
- **Riverpod Docs**: https://riverpod.dev

