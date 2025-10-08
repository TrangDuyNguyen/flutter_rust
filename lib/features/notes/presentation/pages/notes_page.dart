import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../controllers/notes_controller.dart';
import '../providers/note_state_provider.dart';
import '../widgets/add_note_dialog.dart';
import '../widgets/note_card.dart';

class NotesPage extends HookConsumerWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Controller để xử lý business logic
    final controller = ref.watch(notesControllerProvider);
    final notesState = ref.watch(notesProvider);

    // useEffect: Chạy side effect khi widget mount (tương tự initState)
    useEffect(() {
      // Initialize database khi app start
      if (!notesState.isInitialized && !notesState.isLoading) {
        Future.microtask(() => controller.initialize());
      }
      return null; // Cleanup function (không cần cleanup ở đây)
    }, const []); // Empty deps = chỉ chạy 1 lần khi mount

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes App'),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: controller.refresh,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _buildBody(context, ref, controller, notesState),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddNoteDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Note'),
      ),
    );
  }

  void _showAddNoteDialog(BuildContext context) {
    showDialog(context: context, builder: (context) => const AddNoteDialog());
  }

  Widget _buildBody(
    BuildContext context,
    WidgetRef ref,
    NotesController controller,
    NotesState state,
  ) {
    // Hiển thị error nếu có
    if (controller.hasError && !controller.isLoading) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Error: ${controller.errorMessage}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.red),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: controller.refresh,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    // Hiển thị loading
    if (controller.isLoading && !controller.hasNotes) {
      return const Center(child: CircularProgressIndicator());
    }

    // Hiển thị empty state
    if (!controller.hasNotes) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.note_outlined, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 16),
            Text(
              'No notes yet',
              style: TextStyle(fontSize: 20, color: Colors.grey[600]),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap the button below to add your first note',
              style: TextStyle(fontSize: 14, color: Colors.grey[500]),
            ),
          ],
        ),
      );
    }

    // Hiển thị list notes
    return RefreshIndicator(
      onRefresh: controller.refresh,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: controller.notes.length,
        itemBuilder: (context, index) {
          final note = controller.notes[index];
          return NoteCard(note: note);
        },
      ),
    );
  }
}
