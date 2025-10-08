import 'package:equatable/equatable.dart';

/// Domain Entity - Business logic layer
/// Không phụ thuộc vào bất kỳ framework nào
class NoteEntity extends Equatable {
  final int id;
  final String title;
  final String content;

  const NoteEntity({
    required this.id,
    required this.title,
    required this.content,
  });

  @override
  List<Object> get props => [id, title, content];

  @override
  String toString() => 'NoteEntity(id: $id, title: $title, content: $content)';
}
