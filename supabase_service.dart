import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final SupabaseClient client = Supabase.instance.client;

  // 📝 Create Note
  Future<void> addNote(String title, String content) async {
    final user = client.auth.currentUser;
    if (user == null) throw Exception("User not signed in");

    await client.from('notes').insert({
      'title': title,
      'content': content,
      'user_id': user.id,
    });
  }

  // 📄 Read Notes
  Future<List<dynamic>> getNotes() async {
    final user = client.auth.currentUser;
    if (user == null) throw Exception("User not signed in");

    final notes = await client
        .from('notes')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);

    return notes;
  }

  // ✏️ Update Note
  Future<void> updateNote(String id, String title, String content) async {
    await client
        .from('notes')
        .update({'title': title, 'content': content})
        .eq('id', id);
  }

  // ❌ Delete Note
  Future<void> deleteNote(String id) async {
    await client.from('notes').delete().eq('id', id);
  }
}
