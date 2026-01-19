// lib/providers/notes_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/note.dart';
import '../services/notes_service.dart';

// 1️⃣ Service Provider
final notesServiceProvider = Provider<NotesService>((ref) {
  return NotesService(Supabase.instance.client);
});

// 2️⃣ Notes StateNotifier
class NotesNotifier extends StateNotifier<AsyncValue<List<Note>>> {
  final NotesService service;

  NotesNotifier(this.service) : super(const AsyncValue.loading()) {
    fetchNotes();
  }

  Future<void> fetchNotes() async {
    try {
      final notes = await service.getNotes();
      state = AsyncValue.data(notes);
    } catch (e) {
      state = AsyncValue.error(e, StackTrace.current);
    }
  }

  Future<void> addNote(String title, String content) async {
    await service.addNote(title, content);
    await fetchNotes();
  }

  Future<void> updateNote(String id, String title, String content) async {
    await service.updateNote(id, title, content);
    await fetchNotes();
  }

  Future<void> deleteNote(String id) async {
    await service.deleteNote(id);
    await fetchNotes();
  }
}

// 3️⃣ Provider for UI
final notesNotifierProvider =
    StateNotifierProvider<NotesNotifier, AsyncValue<List<Note>>>(
        (ref) => NotesNotifier(ref.watch(notesServiceProvider)));
