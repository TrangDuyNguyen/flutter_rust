import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import '../controllers/add_note_controller.dart';
import '../controllers/notes_controller.dart';
import '../providers/dialog_state_provider.dart';

class AddNoteDialog extends HookConsumerWidget {
  const AddNoteDialog({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Controllers
    final addNoteController = ref.watch(addNoteControllerProvider);
    final notesController = ref.watch(notesControllerProvider);

    // Hooks cho text editing
    final titleController = useTextEditingController();
    final contentController = useTextEditingController();
    final formKey = useMemoized(() => GlobalKey<FormState>());

    // Watch loading state
    final isLoading = ref.watch(
      addNoteDialogProvider.select((state) => state.isLoading),
    );

    // Cleanup khi widget dispose
    useEffect(() {
      return () {
        titleController.dispose();
        contentController.dispose();
      };
    }, []);

    return AlertDialog(
      title: const Text('Add New Note'),
      content: Form(
        key: formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: titleController,
                decoration: const InputDecoration(
                  labelText: 'Title',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.title),
                ),
                validator: notesController.validateTitle,
                enabled: !isLoading,
                autofocus: true,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: contentController,
                decoration: const InputDecoration(
                  labelText: 'Content',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note),
                ),
                maxLines: 5,
                validator: notesController.validateContent,
                enabled: !isLoading,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: isLoading ? null : () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed:
              isLoading
                  ? null
                  : () async {
                    if (formKey.currentState!.validate()) {
                      final success = await addNoteController.saveNote(
                        title: titleController.text,
                        content: contentController.text,
                      );

                      if (context.mounted) {
                        if (success) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Note added successfully!'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Failed to add note'),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      }
                    }
                  },
          child:
              isLoading
                  ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                  : const Text('Save'),
        ),
      ],
    );
  }
}
