import '../../domain/entities/note_entity.dart';
import '../../../../bridge_generated.dart/api.dart' as rust_api;

/// Data Model - Data layer
/// Chuyển đổi giữa Domain Entity và External Data (Rust)
class NoteModel extends NoteEntity {
  const NoteModel({
    required super.id,
    required super.title,
    required super.content,
  });

  /// Chuyển từ Rust Note sang NoteModel
  factory NoteModel.fromRust(rust_api.Note rustNote) {
    return NoteModel(
      id: rustNote.id,
      title: rustNote.title,
      content: rustNote.content,
    );
  }

  /// Chuyển từ NoteEntity sang NoteModel
  factory NoteModel.fromEntity(NoteEntity entity) {
    return NoteModel(
      id: entity.id,
      title: entity.title,
      content: entity.content,
    );
  }

  /// Chuyển sang NoteEntity
  NoteEntity toEntity() {
    return NoteEntity(id: id, title: title, content: content);
  }
}
