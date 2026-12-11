import 'dart:convert'; // Декодирование JSON.
import 'package:http/http.dart' as http; // HTTPS-запросы.
import 'anime.dart'; // Наша модель.

class AnimeApi {
  final _client = http.Client(); // Один HTTP-клиент на экземпляр сервиса.
  final _cache = <int, Anime>{}; // Кэш метаданных на время сессии.
  bool _closed = false; // Не запускаем очередь после закрытия экрана.
  Future<void> _queue = Future.value(); // Очередь: запросы выполняются последовательно.

  Future<Map<String, dynamic>> _get(String path, [Map<String, String>? params]) {
    final result = _queue.then((_) async { // Начинаем после предыдущего запроса.
      if (_closed) throw StateError('Сервис закрыт');
      final uri = Uri.https('api.jikan.moe', '/v4/$path', params);
      try {
        final response = await _client.get(uri).timeout(const Duration(seconds: 15));
        if (response.statusCode == 429) throw Exception('Лимит API. Повторите позже.');
        if (response.statusCode != 200) throw Exception('Ошибка каталога.');
        return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
      } finally {
        await Future<void>.delayed(const Duration(milliseconds: 1100)); // Не спамим API.
      }
    });
    _queue = result.then<void>((_) {}, onError: (Object e, StackTrace s) {}); // Ошибка не ломает очередь.
    return result;
  }

  Future<List<Anime>> catalog(String query, int page) async {
    final data = await _get(query.isEmpty ? 'top/anime' : 'anime', {
      'sfw': 'true', 'page': '$page', 'limit': '24',
      if (query.isNotEmpty) 'q': query, // Поиск выполняется только по кнопке.
    });
    final list = (data['data'] as List).whereType<Map<String, dynamic>>()
        .where(Anime.allowed).map(Anime.fromJson).toList();
    for (final anime in list) { _cache[anime.id] = anime; } // Повторно используем карточки.
    return list;
  }

  Future<Anime?> byId(int id) async {
    if (_cache.containsKey(id)) return _cache[id]; // Нет лишнего запроса.
    final response = await _get('anime/$id'); // Данные конкретного аниме.
    final data = response['data'] as Map<String, dynamic>;
    if (!Anime.allowed(data)) return null; // Проверяем рейтинг и для сохранённых ID.
    final anime = Anime.fromJson(data);
    _cache[id] = anime;
    return anime;
  }

  Future<List<Anime>> resolve(List<int> ids) async {
    final result = <Anime>[];
    for (final id in ids) { // Последовательно загружаем сохранённые записи.
      final anime = await byId(id);
      if (anime != null) result.add(anime);
    }
    return result;
  }

  void dispose() { _closed = true; _client.close(); } // Освобождаем сетевые ресурсы.
}
