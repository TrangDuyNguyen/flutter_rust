import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/entities/note_entity.dart';
import '../../domain/usecases/add_note_usecase.dart';
import 'note_providers.dart';

/// State cho Notes
class NotesState {
  final List<NoteEntity> notes;
  final bool isLoading;
  final String? error;
  final bool isInitialized;

  const NotesState({
    this.notes = const [],
    this.isLoading = false,
    this.error,
    this.isInitialized = false,
  });

  NotesState copyWith({
    List<NoteEntity>? notes,
    bool? isLoading,
    String? error,
    bool? isInitialized,
  }) {
    return NotesState(
      notes: notes ?? this.notes,
      isLoading: isLoading ?? this.isLoading,
      error: error,
      isInitialized: isInitialized ?? this.isInitialized,
    );
  }
}

/// StateNotifier để quản lý Notes State
class NotesNotifier extends StateNotifier<NotesState> {
  final Ref ref;

  NotesNotifier(this.ref) : super(const NotesState());

  /// Khởi tạo database
  Future<void> initializeDatabase() async {
    if (state.isInitialized) return;

    state = state.copyWith(isLoading: true);

    final useCase = ref.read(initializeDatabaseUseCaseProvider);
    final result = await useCase(const NoParams());

    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (success) =>
          state = state.copyWith(isLoading: false, isInitialized: true),
    );
  }

  /// Lấy tất cả notes
  Future<void> loadNotes() async {
    state = state.copyWith(isLoading: true, error: null);

    final useCase = ref.read(getAllNotesUseCaseProvider);
    final result = await useCase(const NoParams());

    result.fold(
      (failure) =>
          state = state.copyWith(isLoading: false, error: failure.message),
      (notes) =>
          state = state.copyWith(isLoading: false, notes: notes, error: null),
    );
  }

  /// Thêm note mới
  Future<bool> addNote(String title, String content) async {
    state = state.copyWith(isLoading: true, error: null);

    final useCase = ref.read(addNoteUseCaseProvider);
    final result = await useCase(AddNoteParams(title: title, content: content));

    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (id) {
        // Reload notes sau khi thêm thành công
        loadNotes();
        return true;
      },
    );
  }

  /// Xóa note
  Future<bool> deleteNote(int id) async {
    state = state.copyWith(isLoading: true, error: null);

    final useCase = ref.read(deleteNoteUseCaseProvider);
    final result = await useCase(id);

    return result.fold(
      (failure) {
        state = state.copyWith(isLoading: false, error: failure.message);
        return false;
      },
      (success) {
        // Reload notes sau khi xóa thành công
        loadNotes();
        return true;
      },
    );
  }
}

/// Provider cho NotesNotifier
final notesProvider = StateNotifierProvider<NotesNotifier, NotesState>((ref) {
  return NotesNotifier(ref);
});
