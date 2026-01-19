import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../providers/notes_provider.dart';
import 'login_page.dart';

class NotesPage extends ConsumerWidget {
  const NotesPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(notesNotifierProvider);
    final notesNotifier = ref.read(notesNotifierProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.lightBlue.shade50, // 🌤 Light blue background
      appBar: AppBar(
        title: const Text('My Notes'),
        backgroundColor: Colors.indigo,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              if (context.mounted) {
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => LoginPage()),
                  (_) => false,
                );
              }
            },
          ),
        ],
      ),

      body: notesAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (notes) {
          if (notes.isEmpty) {
            return const Center(
              child: Text(
                'No notes yet ✍️',
                style: TextStyle(fontSize: 18),
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];

              return Card(
                color: Colors.pink.shade50, // 🌸 Light pink card
                elevation: 4,
                margin: const EdgeInsets.symmetric(vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🔹 Title + Icons
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              note.title,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.indigo),
                            onPressed: () =>
                                _showNoteDialog(context, notesNotifier, note),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () {
                              notesNotifier.deleteNote(note.id);
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // 🔹 Content
                      Text(
                        note.content,
                        style: const TextStyle(fontSize: 15),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.indigo,
        onPressed: () => _showNoteDialog(context, notesNotifier, null),
        child: const Icon(Icons.add),
      ),
    );
  }

  // =========================================================
  // Add / Edit Note Dialog
  // =========================================================
  void _showNoteDialog(BuildContext context, NotesNotifier notifier, note) {
    final titleController =
        TextEditingController(text: note != null ? note.title : '');
    final contentController =
        TextEditingController(text: note != null ? note.content : '');

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(note != null ? 'Edit Note' : 'Add Note'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: contentController,
              decoration: const InputDecoration(labelText: 'Content'),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (note != null) {
                notifier.updateNote(
                  note.id,
                  titleController.text,
                  contentController.text,
                );
              } else {
                notifier.addNote(
                  titleController.text,
                  contentController.text,
                );
              }
              Navigator.pop(context);
            },
            child: Text(note != null ? 'Save' : 'Add'),
          ),
        ],
      ),
    );
  }
}
