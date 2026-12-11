import 'package:supabase_flutter/supabase_flutter.dart'; // Клиент Supabase.

class LibraryService {
  final SupabaseClient db; // Внедряем клиент через конструктор.
  final String userId; // ID сессии, для которой создан сервис.
  LibraryService(this.db, this.userId);

  void _checkSession() { // Не выполняем старые операции после смены аккаунта.
    if (db.auth.currentUser?.id != userId) throw StateError('Сессия завершена');
  }

  Future<List<int>> favorites() async {
    _checkSession();
    final rows = await db.from('favorites').select('anime_id').eq('user_id', userId)
        .order('created_at', ascending: false);
    return rows.map((row) => row['anime_id'] as int).toList(); // Строки в список ID.
  }

  Future<void> setFavorite(int id, bool save) async {
    _checkSession();
    if (save) { // Добавляем запись; конфликт означает, что она уже существует.
      await db.from('favorites').upsert({'user_id': userId, 'anime_id': id},
        onConflict: 'user_id,anime_id', ignoreDuplicates: true);
    } else { // Удаляем ровно одну запись своего пользователя.
      await db.from('favorites').delete().eq('user_id', userId).eq('anime_id', id);
    }
  }

  Future<List<Map<String, dynamic>>> collections() async {
    _checkSession();
    return await db.from('collections').select('id,name').eq('user_id', userId)
        .order('created_at', ascending: false);
  }

  Future<void> createCollection(String name) async {
    _checkSession();
    await db.from('collections').insert({'user_id': userId, 'name': name.trim()});
  }

  Future<void> renameCollection(String id, String name) async {
    _checkSession();
    await db.from('collections').update({'name': name.trim()}).eq('user_id', userId).eq('id', id);
  }

  Future<void> deleteCollection(String id) async {
    _checkSession();
    await db.from('collections').delete().eq('user_id', userId).eq('id', id);
  }

  Future<List<int>> items(String collectionId) async {
    _checkSession();
    final rows = await db.from('collection_items').select('anime_id')
        .eq('user_id', userId).eq('collection_id', collectionId).order('created_at', ascending: false);
    return rows.map((row) => row['anime_id'] as int).toList();
  }

  Future<void> addItem(String collectionId, int animeId) async {
    _checkSession();
    await db.from('collection_items').upsert({
      'collection_id': collectionId, 'user_id': userId, 'anime_id': animeId,
    }, onConflict: 'collection_id,anime_id', ignoreDuplicates: true);
  }

  Future<void> removeItem(String collectionId, int animeId) async {
    _checkSession();
    await db.from('collection_items').delete().eq('user_id', userId)
        .eq('collection_id', collectionId).eq('anime_id', animeId);
  }
}
