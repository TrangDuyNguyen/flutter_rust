import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../providers/dialog_state_provider.dart';
import 'notes_controller.dart';

/// Controller cho Add Note Dialog
/// Quản lý logic của việc thêm note mới
class AddNoteController {
  final Ref ref;

  AddNoteController(this.ref);

  // Getters
  AddNoteDialogState get dialogState => ref.read(addNoteDialogProvider);
  bool get isLoading => dialogState.isLoading;

  /// Set loading state
  void setLoading(bool loading) {
    ref.read(addNoteDialogProvider.notifier).state = dialogState.copyWith(
      isLoading: loading,
    );
  }

  /// Xử lý save note
  Future<bool> saveNote({
    required String title,
    required String content,
  }) async {
    // Validate
    final controller = ref.read(notesControllerProvider);
    final titleError = controller.validateTitle(title);
    final contentError = controller.validateContent(content);

    if (titleError != null || contentError != null) {
      return false;
    }

    // Set loading
    setLoading(true);

    try {
      // Save note
      final success = await controller.addNote(
        title: title.trim(),
        content: content.trim(),
      );

      return success;
    } finally {
      // Reset loading
      setLoading(false);
    }
  }

  /// Reset dialog state
  void reset() {
    ref.read(addNoteDialogProvider.notifier).state = const AddNoteDialogState();
  }
}

/// Provider cho AddNoteController
final addNoteControllerProvider = Provider.autoDispose<AddNoteController>((
  ref,
) {
  return AddNoteController(ref);
});
