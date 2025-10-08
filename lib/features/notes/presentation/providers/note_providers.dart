import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/datasources/note_rust_datasource.dart';
import '../../data/repositories/note_repository_impl.dart';
import '../../domain/repositories/note_repository.dart';
import '../../domain/usecases/add_note_usecase.dart';
import '../../domain/usecases/delete_note_usecase.dart';
import '../../domain/usecases/get_all_notes_usecase.dart';
import '../../domain/usecases/initialize_database_usecase.dart';

/// Dependency Injection using Riverpod
/// Tuân thủ Dependency Inversion Principle

// Data Source Provider
final noteDataSourceProvider = Provider<NoteDataSource>((ref) {
  return NoteRustDataSource();
});

// Repository Provider
final noteRepositoryProvider = Provider<NoteRepository>((ref) {
  final dataSource = ref.watch(noteDataSourceProvider);
  return NoteRepositoryImpl(dataSource);
});

// Use Case Providers
final initializeDatabaseUseCaseProvider = Provider<InitializeDatabaseUseCase>((
  ref,
) {
  final repository = ref.watch(noteRepositoryProvider);
  return InitializeDatabaseUseCase(repository);
});

final getAllNotesUseCaseProvider = Provider<GetAllNotesUseCase>((ref) {
  final repository = ref.watch(noteRepositoryProvider);
  return GetAllNotesUseCase(repository);
});

final addNoteUseCaseProvider = Provider<AddNoteUseCase>((ref) {
  final repository = ref.watch(noteRepositoryProvider);
  return AddNoteUseCase(repository);
});

final deleteNoteUseCaseProvider = Provider<DeleteNoteUseCase>((ref) {
  final repository = ref.watch(noteRepositoryProvider);
  return DeleteNoteUseCase(repository);
});
