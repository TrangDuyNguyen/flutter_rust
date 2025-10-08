import 'package:flutter_riverpod/flutter_riverpod.dart';

/// State cho Add Note Dialog
class AddNoteDialogState {
  final String title;
  final String content;
  final bool isLoading;

  const AddNoteDialogState({
    this.title = '',
    this.content = '',
    this.isLoading = false,
  });

  AddNoteDialogState copyWith({
    String? title,
    String? content,
    bool? isLoading,
  }) {
    return AddNoteDialogState(
      title: title ?? this.title,
      content: content ?? this.content,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

/// Provider cho Add Note Dialog State
final addNoteDialogProvider = StateProvider.autoDispose<AddNoteDialogState>(
  (ref) => const AddNoteDialogState(),
);
