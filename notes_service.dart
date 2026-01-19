// lib/services/notes_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/note.dart';

class NotesService {
  final SupabaseClient client;

  NotesService(this.client);

  Future<List<Note>> getNotes() async {
    final user = client.auth.currentUser;
    if (user == null) throw Exception("User not signed in");

    final response = await client
        .from('notes')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    if (response is List) {
      return response.map((e) => Note.fromJson(e)).toList();
    }
    return [];
  }

  Future<void> addNote(String title, String content) async {
    final user = client.auth.currentUser!;
    await client.from('notes').insert({
      'title': title,
      'content': content,
      'user_id': user.id,
    });
  }

  Future<void> updateNote(String id, String title, String content) async {
    await client
        .from('notes')
        .update({'title': title, 'content': content}).eq('id', id);
  }

  Future<void> deleteNote(String id) async {
    await client.from('notes').delete().eq('id', id);
  }
}
