import 'package:aniverse/anime.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Handles missing optional catalogue metadata', () {
    final anime = Anime.fromJson({'mal_id': 1});
    expect(anime.title, 'Без названия');
    expect(anime.synopsis, 'Описание отсутствует');
    expect(anime.genres, 'Жанр не указан');
    expect(anime.image, isEmpty);
    expect(anime.score, isNull);
    expect(anime.episodes, isNull);
    expect(anime.year, isNull);
  });

  test('Parses titles, numeric scores, genres and fallback air date', () {
    final anime = Anime.fromJson({
      'mal_id': 20,
      'title': 'Original',
      'title_english': 'English title',
      'score': 8,
      'episodes': 24,
      'aired': {'from': '2002-10-03T00:00:00+00:00'},
      'genres': [{'name': 'Action'}, {'name': 'Adventure'}],
    });
    expect(anime.id, 20);
    expect(anime.title, 'English title');
    expect(anime.score, 8.0);
    expect(anime.episodes, 24);
    expect(anime.year, 2002);
    expect(anime.genres, 'Action · Adventure');
  });

  test('Allows posters only from the trusted HTTPS CDN', () {
    for (final url in [
      'http://cdn.myanimelist.net/poster.jpg',
      'https://cdn.myanimelist.net.example.org/poster.jpg',
      'https://example.org/poster.jpg',
      'javascript:alert(1)',
    ]) {
      final anime = Anime.fromJson({
        'mal_id': 1,
        'images': {'jpg': {'large_image_url': url}},
      });
      expect(anime.image, isEmpty, reason: url);
    }
    const trusted = 'https://cdn.myanimelist.net/poster.jpg';
    expect(Anime.fromJson({
      'mal_id': 1,
      'images': {'jpg': {'image_url': trusted}},
    }).image, trusted);
  });

  test('Excludes unknown and adult ratings', () {
    for (final rating in [null, '', 'R - 17+ (violence & profanity)', 'Rx - Hentai']) {
      expect(Anime.allowed({'rating': rating}), isFalse);
    }
    for (final rating in ['G - All Ages', 'PG - Children', 'PG-13 - Teens 13 or older']) {
      expect(Anime.allowed({'rating': rating}), isTrue);
    }
  });
}
