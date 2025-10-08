import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../../domain/entities/note_entity.dart';
import '../providers/note_state_provider.dart';

/// Controller để quản lý business logic cho Notes feature
/// Tuân thủ Single Responsibility: chỉ lo xử lý user actions và state updates
class NotesController {
  final Ref ref;

  NotesController(this.ref);

  // Getters để truy cập state và use cases
  NotesState get state => ref.read(notesProvider);
  NotesNotifier get notifier => ref.read(notesProvider.notifier);

  /// Khởi tạo database khi app start
  Future<void> initialize() async {
    await notifier.initializeDatabase();
    await notifier.loadNotes();
  }

  /// Refresh danh sách notes
  Future<void> refresh() async {
    await notifier.loadNotes();
  }

  /// Thêm note mới
  Future<bool> addNote({required String title, required String content}) async {
    return await notifier.addNote(title, content);
  }

  /// Xóa note theo ID
  Future<bool> deleteNote(int id) async {
    return await notifier.deleteNote(id);
  }

  /// Validate input trước khi thêm note
  String? validateTitle(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter a title';
    }
    if (value.trim().length < 3) {
      return 'Title must be at least 3 characters';
    }
    return null;
  }

  /// Validate content
  String? validateContent(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter content';
    }
    if (value.trim().length < 5) {
      return 'Content must be at least 5 characters';
    }
    return null;
  }

  /// Check xem có notes nào không
  bool get hasNotes => state.notes.isNotEmpty;

  /// Check xem đang loading không
  bool get isLoading => state.isLoading;

  /// Check xem có error không
  bool get hasError => state.error != null;

  /// Get error message
  String? get errorMessage => state.error;

  /// Get danh sách notes
  List<NoteEntity> get notes => state.notes;

  /// Check xem database đã được khởi tạo chưa
  bool get isInitialized => state.isInitialized;
}

/// Provider cho NotesController
final notesControllerProvider = Provider<NotesController>((ref) {
  return NotesController(ref);
});
