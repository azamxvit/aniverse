// Модель: преобразует внешний JSON в типизированный объект Dart.
class Anime {
  final int id; // Идентификатор MyAnimeList.
  final String title, image, synopsis, genres; // Название, постер, описание, жанры.
  final int? year, episodes; // Эти данные иногда отсутствуют.
  final double? score; // Оценка может быть null.

  const Anime({required this.id, required this.title, required this.image,
    required this.synopsis, required this.genres, this.year, this.episodes, this.score});

  // Разрешаем только известные возрастные категории; неизвестные скрываем.
  static bool allowed(Map<String, dynamic> json) => const {
    'G - All Ages', 'PG - Children', 'PG-13 - Teens 13 or older',
  }.contains(json['rating']);

  factory Anime.fromJson(Map<String, dynamic> json) {
    final jpg = (json['images'] as Map?)?['jpg'] as Map?; // Вложенный объект images.jpg.
    final rawImage = (jpg?['large_image_url'] ?? jpg?['image_url'] ?? '').toString();
    final uri = Uri.tryParse(rawImage); // Безопасно разбираем адрес постера.
    final image = uri != null && uri.scheme == 'https' && uri.host == 'cdn.myanimelist.net'
        ? rawImage : ''; // Не загружаем неизвестные адреса.
    final aired = json['aired'] as Map?; // Сведения о дате выпуска.
    final date = DateTime.tryParse((aired?['from'] ?? '').toString());
    final genres = (json['genres'] as List? ?? []) // Список жанров из API.
        .whereType<Map>().map((g) => g['name'].toString()).join(' · ');
    return Anime( // Создаём объект с безопасными значениями по умолчанию.
      id: json['mal_id'] as int,
      title: (json['title_english'] ?? json['title'] ?? 'Без названия').toString(),
      image: image,
      synopsis: (json['synopsis'] ?? 'Описание отсутствует').toString(),
      genres: genres.isEmpty ? 'Жанр не указан' : genres,
      year: (json['year'] as int?) ?? date?.year,
      episodes: json['episodes'] as int?,
      score: (json['score'] as num?)?.toDouble(),
    );
  }
}
