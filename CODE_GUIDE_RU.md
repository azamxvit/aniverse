# ANIVERSE — построчный разбор исходников

Читайте вместе с исходниками. Номера строк соответствуют файлам из архива **до** автоматического форматирования. Пустые строки разделяют блоки; они не выполняются. В Dart `()` — параметры/вызов, `{}` — блок или Map, `[]` — список или индекс, `;` завершает инструкцию, запятая разделяет параметры. `_` в начале имени делает его приватным в библиотеке. `final` запрещает переназначение, `const` — константная конфигурация. `@override` явно помечает переопределение. В SQL `--` обозначает комментарий.

## supabase/schema.sql

**Строка 1.** Комментарий для читателя: Запускайте один раз в новом проекте через SQL Editor.

```sql
-- Запускайте один раз в новом проекте через SQL Editor.
```

**Строка 2.** BEGIN открывает транзакцию схемы.

```sql
begin; -- Все изменения схемы применяются одной транзакцией.
```

**Строка 4.** Комментарий для читателя: Избранное: личный список идентификаторов аниме.

```sql
-- Избранное: личный список идентификаторов аниме.
```

**Строка 5.** Создаём таблицу личного избранного в схеме public.

```sql
create table public.favorites (
```

**Строка 6.** UUID обязателен; по умолчанию берётся auth.uid(), внешний ключ на auth.users удаляет записи при удалении аккаунта.

```sql
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
```

**Строка 7.** Положительный целочисленный ID каталога; CHECK проверяется PostgreSQL.

```sql
  anime_id integer not null check (anime_id > 0), -- MAL ID из Jikan.
```

**Строка 8.** Серверное время с часовым поясом.

```sql
  created_at timestamptz not null default now(), -- Время сохранения на сервере.
```

**Строка 9.** Составной PK предотвращает дубликат одного аниме у одного пользователя.

```sql
  primary key (user_id, anime_id) -- Запрет дубликатов у одного пользователя.
```

**Строка 10.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```sql
);
```

**Строка 12.** Комментарий для читателя: Подборки: отдельные именованные списки пользователя.

```sql
-- Подборки: отдельные именованные списки пользователя.
```

**Строка 13.** Создаём таблицу подборок.

```sql
create table public.collections (
```

**Строка 14.** Первичный UUID генерируется сервером.

```sql
  id uuid primary key default gen_random_uuid(), -- UUID создаёт PostgreSQL.
```

**Строка 15.** UUID владельца обязателен, внешний ключ с каскадным удалением.

```sql
  user_id uuid not null default auth.uid() references auth.users(id) on delete cascade,
```

**Строка 16.** Название обязательно; после trim проверяем длину 1–60 символов.

```sql
  name text not null check (char_length(btrim(name)) between 1 and 60),
```

**Строка 17.** Время создания сервером.

```sql
  created_at timestamptz not null default now(),
```

**Строка 18.** Составное UNIQUE позволяет ссылаться одновременно на ID и владельца.

```sql
  unique (id, user_id), -- Нужен составной внешний ключ ниже.
```

**Строка 19.** Владелец не может создать две подборки с точно одинаковым названием.

```sql
  unique (user_id, name) -- Запрет одинаковых названий у владельца.
```

**Строка 20.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```sql
);
```

**Строка 21.** Индекс ускоряет выборку по владельцу.

```sql
create index collections_user_idx on public.collections(user_id);
```

**Строка 23.** Комментарий для читателя: Связь многие-ко-многим между подборками и аниме.

```sql
-- Связь многие-ко-многим между подборками и аниме.
```

**Строка 24.** Создаём таблицу связей подборок и аниме.

```sql
create table public.collection_items (
```

**Строка 25.** UUID подборки обязателен.

```sql
  collection_id uuid not null,
```

**Строка 26.** UUID владельца обязателен, default — текущий пользователь.

```sql
  user_id uuid not null default auth.uid(),
```

**Строка 27.** Положительный ID аниме.

```sql
  anime_id integer not null check (anime_id > 0),
```

**Строка 28.** Время добавления связи.

```sql
  created_at timestamptz not null default now(),
```

**Строка 29.** Составной PK исключает повтор в одной подборке.

```sql
  primary key (collection_id, anime_id), -- Без повторов в одной подборке.
```

**Строка 30.** Составной FK связывает подборку и её владельца; удаление подборки удаляет её связи.

```sql
  foreign key (collection_id, user_id) references public.collections(id, user_id) on delete cascade
```

**Строка 31.** Комментарий для читателя: Оба поля должны совпасть: нельзя добавить запись в чужую подборку.

```sql
  -- Оба поля должны совпасть: нельзя добавить запись в чужую подборку.
```

**Строка 32.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```sql
);
```

**Строка 33.** Индекс для фильтра по владельцу.

```sql
create index collection_items_user_idx on public.collection_items(user_id);
```

**Строка 35.** Комментарий для читателя: Включаем серверную проверку каждой строки.

```sql
-- Включаем серверную проверку каждой строки.
```

**Строка 36.** Включаем RLS для favorites.

```sql
alter table public.favorites enable row level security;
```

**Строка 37.** Включаем RLS для collections.

```sql
alter table public.collections enable row level security;
```

**Строка 38.** Включаем RLS для collection_items.

```sql
alter table public.collection_items enable row level security;
```

**Строка 40.** Комментарий для читателя: Убираем у API-ролей все исходные права на эти таблицы.

```sql
-- Убираем у API-ролей все исходные права на эти таблицы.
```

**Строка 41.** Отзываем исходные права публичных и API-ролей на эти таблицы.

```sql
revoke all on public.favorites, public.collections, public.collection_items from anon, authenticated, public;
```

**Строка 42.** Комментарий для читателя: Выдаём только необходимые операции; UPDATE нужен только для переименования.

```sql
-- Выдаём только необходимые операции; UPDATE нужен только для переименования.
```

**Строка 43.** Разрешаем authenticated только SELECT, INSERT, DELETE при соблюдении RLS.

```sql
grant select, insert, delete on public.favorites, public.collections, public.collection_items to authenticated;
```

**Строка 44.** Выдаём UPDATE только столбца name подборок; владелец не может изменить user_id.

```sql
grant update (name) on public.collections to authenticated;
```

**Строка 46.** Комментарий для читателя: USING проверяет доступ к существующим строкам; WITH CHECK — к новым.

```sql
-- USING проверяет доступ к существующим строкам; WITH CHECK — к новым.
```

**Строка 47.** SELECT разрешает читать только строки, чей user_id совпадает с auth.uid().

```sql
create policy favorites_select on public.favorites for select to authenticated using ((select auth.uid()) = user_id);
```

**Строка 48.** INSERT разрешает только создание строки с собственным UUID.

```sql
create policy favorites_insert on public.favorites for insert to authenticated with check ((select auth.uid()) = user_id);
```

**Строка 49.** DELETE допускает удаление только своей строки избранного.

```sql
create policy favorites_delete on public.favorites for delete to authenticated using ((select auth.uid()) = user_id);
```

**Строка 51.** SELECT для подборок ограничивает владельца.

```sql
create policy collections_select on public.collections for select to authenticated using ((select auth.uid()) = user_id);
```

**Строка 52.** INSERT для подборок проверяет владельца новой строки.

```sql
create policy collections_insert on public.collections for insert to authenticated with check ((select auth.uid()) = user_id);
```

**Строка 53.** UPDATE проверяет владельца до и после изменения; дополнительно действует grant update(name).

```sql
create policy collections_update on public.collections for update to authenticated using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
```

**Строка 54.** DELETE позволяет удалять только свою подборку.

```sql
create policy collections_delete on public.collections for delete to authenticated using ((select auth.uid()) = user_id);
```

**Строка 56.** SELECT связей ограничивает user_id.

```sql
create policy items_select on public.collection_items for select to authenticated using ((select auth.uid()) = user_id);
```

**Строка 57.** INSERT связей проверяет user_id, а составной FK дополнительно проверяет принадлежность подборки.

```sql
create policy items_insert on public.collection_items for insert to authenticated with check ((select auth.uid()) = user_id);
```

**Строка 58.** DELETE разрешает удалять только собственные связи.

```sql
create policy items_delete on public.collection_items for delete to authenticated using ((select auth.uid()) = user_id);
```

**Строка 59.** COMMIT подтверждает транзакцию.

```sql
commit; -- Подтверждаем транзакцию.
```

## lib/main.dart

**Строка 1.** Импорт Material-виджетов: MaterialApp, Scaffold, ThemeData и других.

```dart
import 'package:flutter/material.dart'; // Material 3 и основные виджеты.
```

**Строка 2.** Импорт SDK Supabase: клиент, AuthState и параметры хранения.

```dart
import 'package:supabase_flutter/supabase_flutter.dart'; // Auth и Data API.
```

**Строка 3.** Подключение локального экрана входа.

```dart
import 'auth_page.dart'; // Экран входа и регистрации.
```

**Строка 4.** Подключение домашнего экрана.

```dart
import 'home_page.dart'; // Закрытая часть приложения.
```

**Строка 6.** Точка входа асинхронна: до построения интерфейса требуется инициализировать SDK.

```dart
Future<void> main() async { // Сначала конфигурация, затем UI.
```

**Строка 7.** Готовим Flutter binding, чтобы платформенные плагины работали до runApp.

```dart
  WidgetsFlutterBinding.ensureInitialized(); // Инициализация платформенных плагинов.
```

**Строка 8.** Читаем URL из параметров компиляции; const означает константу времени компиляции.

```dart
  const url = String.fromEnvironment('SUPABASE_URL'); // Публичный URL из --dart-define.
```

**Строка 9.** Читаем публичный ключ; это не секрет.

```dart
  const key = String.fromEnvironment('SUPABASE_KEY'); // Только publishable key.
```

**Строка 10.** Проверяем HTTPS и формат publishable key. || означает логическое ИЛИ, ! — отрицание.

```dart
  if (!url.startsWith('https://') || !key.startsWith('sb_publishable_')) {
```

**Строка 11.** При неправильной конфигурации показываем понятное сообщение.

```dart
    runApp(const MaterialApp(home: Scaffold(body: Center(child: Text('Укажите HTTPS URL и publishable key')))));
```

**Строка 12.** Выходим из main, не обращаясь к Supabase.

```dart
    return; // Не запускаем приложение с некорректной конфигурацией.
```

**Строка 13.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 14.** Асинхронно настраиваем клиент Supabase; debug: false отключает отладочное логирование SDK.

```dart
  await Supabase.initialize(url: url, publishableKey: key, debug: false,
```

**Строка 15.** EmptyLocalStorage запрещает сохранение сессии на диск; detectSessionInUri выключает обработку deep links.

```dart
    authOptions: const FlutterAuthClientOptions(localStorage: EmptyLocalStorage(), detectSessionInUri: false),
```

**Строка 16.** Завершаем initialize; ожидаем его до runApp.

```dart
  ); // Токены сессии только в памяти: после завершения процесса нужен новый вход.
```

**Строка 17.** Передаём корневой виджет Flutter.

```dart
  runApp(const Aniverse()); // Запуск приложения.
```

**Строка 18.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
}
```

**Строка 20.** Корневой виджет не имеет собственного изменяемого состояния.

```dart
class Aniverse extends StatelessWidget {
```

**Строка 21.** Конструктор передает необязательный key родителю.

```dart
  const Aniverse({super.key});
```

**Строка 22.** Помечаем переопределение метода или свойства родительского класса.

```dart
  @override
```

**Строка 23.** build возвращает дерево виджетов; context описывает его место в Element Tree.

```dart
  Widget build(BuildContext context) {
```

**Строка 24.** MaterialApp предоставляет тему, навигацию и локализацию.

```dart
    return MaterialApp(
```

**Строка 25.** Имя приложения и отключение DEBUG-баннера (не режим сборки).

```dart
      title: 'ANIVERSE', debugShowCheckedModeBanner: false,
```

**Строка 26.** Создаём тему приложения.

```dart
      theme: ThemeData(
```

**Строка 27.** Включаем Material 3 и тёмное оформление.

```dart
        useMaterial3: true, brightness: Brightness.dark,
```

**Строка 28.** Создаём согласованную тёмную палитру от фиолетового исходного цвета.

```dart
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB49AFF), brightness: Brightness.dark),
```

**Строка 29.** Задаём фон экранов через ARGB-цвет.

```dart
        scaffoldBackgroundColor: const Color(0xFF101019),
```

**Строка 30.** Общий стиль полей ввода: заливка и рамка.

```dart
        inputDecorationTheme: InputDecorationTheme(filled: true,
```

**Строка 31.** Скругление 18 логических пикселей, без видимой линии рамки.

```dart
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none)),
```

**Строка 32.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
      ),
```

**Строка 33.** Первый виджет — AuthGate, а не каталог напрямую.

```dart
      home: const AuthGate(), // Вход либо закрытая часть по состоянию сессии.
```

**Строка 34.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    );
```

**Строка 35.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 36.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
}
```

**Строка 38.** AuthGate решает, какую ветку интерфейса показывать.

```dart
class AuthGate extends StatelessWidget {
```

**Строка 39.** Конструктор виджета.

```dart
  const AuthGate({super.key});
```

**Строка 40.** Помечаем переопределение метода или свойства родительского класса.

```dart
  @override
```

**Строка 41.** Метод построения дерева.

```dart
  Widget build(BuildContext context) {
```

**Строка 42.** Получаем сервис аутентификации из единственного клиента SDK.

```dart
    final auth = Supabase.instance.client.auth;
```

**Строка 43.** StreamBuilder перестраивает интерфейс при событиях AuthState.

```dart
    return StreamBuilder<AuthState>( // Слушаем вход, выход, обновление токена.
```

**Строка 44.** Поток входа, выхода и обновления токена.

```dart
      stream: auth.onAuthStateChange,
```

**Строка 45.** builder получает контекст и snapshot потока.

```dart
      builder: (context, snapshot) {
```

**Строка 46.** Берём текущую сессию клиента.

```dart
        final session = auth.currentSession; // SDK хранит активную сессию.
```

**Строка 47.** Без сессии показываем форму входа.

```dart
        if (session == null) return const AuthPage();
```

**Строка 48.** Комментарий для читателя: Ключ заставляет Flutter удалить старое состояние при смене пользователя.

```dart
        // Ключ заставляет Flutter удалить старое состояние при смене пользователя.
```

**Строка 49.** Создаём отдельный Navigator закрытой части.

```dart
        return Navigator(
```

**Строка 50.** Ключ зависит от UUID; при смене пользователя старое дерево удаляется вместе с маршрутами.

```dart
          key: ValueKey(session.user.id), // Отдельный стек маршрутов для аккаунта.
```

**Строка 51.** Фабрика начального маршрута Navigator.

```dart
          onGenerateRoute: (_) => MaterialPageRoute<void>(
```

**Строка 52.** Строим домашний экран и передаём UUID владельца.

```dart
            builder: (_) => HomePage(userId: session.user.id),
```

**Строка 53.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
          ),
```

**Строка 54.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
        );
```

**Строка 55.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
      },
```

**Строка 56.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    );
```

**Строка 57.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 58.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
}
```

## lib/anime.dart

**Строка 1.** Комментарий для читателя: Модель: преобразует внешний JSON в типизированный объект Dart.

```dart
// Модель: преобразует внешний JSON в типизированный объект Dart.
```

**Строка 2.** Объявляем класс модели одного аниме.

```dart
class Anime {
```

**Строка 3.** Неизменяемый числовой ID из внешнего каталога.

```dart
  final int id; // Идентификатор MyAnimeList.
```

**Строка 4.** Четыре неизменяемых строковых поля для UI.

```dart
  final String title, image, synopsis, genres; // Название, постер, описание, жанры.
```

**Строка 5.** Знак ? разрешает null для неизвестного года и числа серий.

```dart
  final int? year, episodes; // Эти данные иногда отсутствуют.
```

**Строка 6.** Оценка — число с дробной частью или null.

```dart
  final double? score; // Оценка может быть null.
```

**Строка 8.** Константный конструктор; required требует передать именованные аргументы.

```dart
  const Anime({required this.id, required this.title, required this.image,
```

**Строка 9.** Продолжение конструктора: описание и жанры обязательны, числовые поля могут отсутствовать.

```dart
    required this.synopsis, required this.genres, this.year, this.episodes, this.score});
```

**Строка 11.** Комментарий для читателя: Разрешаем только известные возрастные категории; неизвестные скрываем.

```dart
  // Разрешаем только известные возрастные категории; неизвестные скрываем.
```

**Строка 12.** Статическая проверка рейтинга: множество допустимых значений не требует объекта Anime.

```dart
  static bool allowed(Map<String, dynamic> json) => const {
```

**Строка 13.** Категории, допускаемые учебным каталогом.

```dart
    'G - All Ages', 'PG - Children', 'PG-13 - Teens 13 or older',
```

**Строка 14.** contains проверяет вхождение рейтинга JSON в множество; неизвестное значение исключается.

```dart
  }.contains(json['rating']);
```

**Строка 16.** Именованный factory-конструктор преобразует Map JSON в Anime.

```dart
  factory Anime.fromJson(Map<String, dynamic> json) {
```

**Строка 17.** as Map? проверяет тип вложенной структуры, ?.[ ] в форме ?['jpg'] безопасно обращается к nullable Map.

```dart
    final jpg = (json['images'] as Map?)?['jpg'] as Map?; // Вложенный объект images.jpg.
```

**Строка 18.** Предпочитаем большой постер, иначе обычный, иначе пустую строку. ?? — значение по умолчанию.

```dart
    final rawImage = (jpg?['large_image_url'] ?? jpg?['image_url'] ?? '').toString();
```

**Строка 19.** Пытаемся разобрать адрес без исключения при невалидном URI.

```dart
    final uri = Uri.tryParse(rawImage); // Безопасно разбираем адрес постера.
```

**Строка 20.** Разрешаем только HTTPS и конкретный домен CDN.

```dart
    final image = uri != null && uri.scheme == 'https' && uri.host == 'cdn.myanimelist.net'
```

**Строка 21.** Тернарный оператор возвращает разрешённый адрес или пустую строку.

```dart
        ? rawImage : ''; // Не загружаем неизвестные адреса.
```

**Строка 22.** Получаем объект с датой показа, допускаем null.

```dart
    final aired = json['aired'] as Map?; // Сведения о дате выпуска.
```

**Строка 23.** DateTime.tryParse возвращает дату или null; отсутствие даты заменяем пустой строкой.

```dart
    final date = DateTime.tryParse((aired?['from'] ?? '').toString());
```

**Строка 24.** Получаем список жанров или пустой List.

```dart
    final genres = (json['genres'] as List? ?? []) // Список жанров из API.
```

**Строка 25.** Отбрасываем не-Map элементы, берём имена и соединяем через точку-разделитель.

```dart
        .whereType<Map>().map((g) => g['name'].toString()).join(' · ');
```

**Строка 26.** Создаём и возвращаем экземпляр модели.

```dart
    return Anime( // Создаём объект с безопасными значениями по умолчанию.
```

**Строка 27.** Сопоставляем mal_id с полем id, проверяя тип int.

```dart
      id: json['mal_id'] as int,
```

**Строка 28.** Английское название предпочтительно, затем обычное, затем заглушка.

```dart
      title: (json['title_english'] ?? json['title'] ?? 'Без названия').toString(),
```

**Строка 29.** Передаём ранее проверенный URL постера.

```dart
      image: image,
```

**Строка 30.** Если описания нет, возвращаем текст-заглушку.

```dart
      synopsis: (json['synopsis'] ?? 'Описание отсутствует').toString(),
```

**Строка 31.** Не показываем пустой жанр: используем заглушку.

```dart
      genres: genres.isEmpty ? 'Жанр не указан' : genres,
```

**Строка 32.** Берём год API, а если отсутствует — год даты начала показа.

```dart
      year: (json['year'] as int?) ?? date?.year,
```

**Строка 33.** Получаем число серий, допускаем null.

```dart
      episodes: json['episodes'] as int?,
```

**Строка 34.** num принимает int и double; ?.toDouble выполняется только при ненулевой оценке.

```dart
      score: (json['score'] as num?)?.toDouble(),
```

**Строка 35.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    );
```

**Строка 36.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 37.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
}
```

## lib/anime_api.dart

**Строка 1.** Стандартная библиотека Dart для UTF-8 и JSON.

```dart
import 'dart:convert'; // Декодирование JSON.
```

**Строка 2.** HTTP-пакет с псевдонимом http, чтобы явно указывать источник функций.

```dart
import 'package:http/http.dart' as http; // HTTPS-запросы.
```

**Строка 3.** Локальная модель Anime.

```dart
import 'anime.dart'; // Наша модель.
```

**Строка 5.** Объявляем сетевой сервис каталога.

```dart
class AnimeApi {
```

**Строка 6.** Один HTTP-клиент переиспользует соединения.

```dart
  final _client = http.Client(); // Один HTTP-клиент на экземпляр сервиса.
```

**Строка 7.** Map сопоставляет ID с уже загруженной моделью.

```dart
  final _cache = <int, Anime>{}; // Кэш метаданных на время сессии.
```

**Строка 8.** Флаг закрытия сервиса блокирует новые запросы после dispose.

```dart
  bool _closed = false; // Не запускаем очередь после закрытия экрана.
```

**Строка 9.** Изначально очередь содержит уже завершённый Future.

```dart
  Future<void> _queue = Future.value(); // Очередь: запросы выполняются последовательно.
```

**Строка 11.** Приватная функция GET; квадратные скобки обозначают необязательный позиционный параметр.

```dart
  Future<Map<String, dynamic>> _get(String path, [Map<String, String>? params]) {
```

**Строка 12.** then ставит асинхронный запрос после предыдущего элемента очереди.

```dart
    final result = _queue.then((_) async { // Начинаем после предыдущего запроса.
```

**Строка 13.** Если сервис закрыт, прерываем вызов.

```dart
      if (_closed) throw StateError('Сервис закрыт');
```

**Строка 14.** Формируем HTTPS URI с фиксированным хостом, путём и кодированием параметров.

```dart
      final uri = Uri.https('api.jikan.moe', '/v4/$path', params);
```

**Строка 15.** try охватывает сетевую операцию.

```dart
      try {
```

**Строка 16.** GET возвращает Future ответа; timeout ограничивает ожидание 15 секундами.

```dart
        final response = await _client.get(uri).timeout(const Duration(seconds: 15));
```

**Строка 17.** 429 — превышение лимита, превращаем ответ в исключение.

```dart
        if (response.statusCode == 429) throw Exception('Лимит API. Повторите позже.');
```

**Строка 18.** Любой иной код, кроме 200, рассматриваем как ошибку.

```dart
        if (response.statusCode != 200) throw Exception('Ошибка каталога.');
```

**Строка 19.** Декодируем байты UTF-8, парсим JSON и проверяем тип корневого объекта.

```dart
        return jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
```

**Строка 20.** finally выполнится и после успеха, и после ошибки.

```dart
      } finally {
```

**Строка 21.** Выдерживаем паузу 1100 мс перед завершением элемента очереди.

```dart
        await Future<void>.delayed(const Duration(milliseconds: 1100)); // Не спамим API.
```

**Строка 22.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
      }
```

**Строка 23.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    });
```

**Строка 24.** Сохраняем Future завершения без результата; обработчик ошибки позволяет очереди продолжать работу.

```dart
    _queue = result.then<void>((_) {}, onError: (Object e, StackTrace s) {}); // Ошибка не ломает очередь.
```

**Строка 25.** Возвращаем исходный Future с результатом или исключением.

```dart
    return result;
```

**Строка 26.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 28.** Метод каталога принимает поисковую строку и номер страницы.

```dart
  Future<List<Anime>> catalog(String query, int page) async {
```

**Строка 29.** Пустой запрос обращается к top/anime, непустой — к anime.

```dart
    final data = await _get(query.isEmpty ? 'top/anime' : 'anime', {
```

**Строка 30.** Запрашиваем SFW, страницу и до 24 элементов.

```dart
      'sfw': 'true', 'page': '$page', 'limit': '24',
```

**Строка 31.** Collection-if добавляет q только для поиска.

```dart
      if (query.isNotEmpty) 'q': query, // Поиск выполняется только по кнопке.
```

**Строка 32.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    });
```

**Строка 33.** Поле data содержит список JSON-объектов; оставляем подходящий тип.

```dart
    final list = (data['data'] as List).whereType<Map<String, dynamic>>()
```

**Строка 34.** Проверяем возрастной рейтинг и преобразуем каждый объект через factory.

```dart
        .where(Anime.allowed).map(Anime.fromJson).toList();
```

**Строка 35.** Сохраняем каждую карточку в кэш по ID.

```dart
    for (final anime in list) { _cache[anime.id] = anime; } // Повторно используем карточки.
```

**Строка 36.** Возвращаем список готовых моделей.

```dart
    return list;
```

**Строка 37.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 39.** Запрос одного аниме; Anime? допускает отсутствие результата после фильтра.

```dart
  Future<Anime?> byId(int id) async {
```

**Строка 40.** Если модель уже есть в кэше, не обращаемся к API.

```dart
    if (_cache.containsKey(id)) return _cache[id]; // Нет лишнего запроса.
```

**Строка 41.** Запрашиваем ресурс по идентификатору.

```dart
    final response = await _get('anime/$id'); // Данные конкретного аниме.
```

**Строка 42.** Извлекаем JSON-объект аниме из data.

```dart
    final data = response['data'] as Map<String, dynamic>;
```

**Строка 43.** Повторно проверяем рейтинг для сохранённых ID; неподходящие не отображаем.

```dart
    if (!Anime.allowed(data)) return null; // Проверяем рейтинг и для сохранённых ID.
```

**Строка 44.** Преобразуем JSON в Anime.

```dart
    final anime = Anime.fromJson(data);
```

**Строка 45.** Сохраняем модель в кэш.

```dart
    _cache[id] = anime;
```

**Строка 46.** Возвращаем модель вызывающему коду.

```dart
    return anime;
```

**Строка 47.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 49.** Метод восстанавливает карточки по списку сохранённых ID.

```dart
  Future<List<Anime>> resolve(List<int> ids) async {
```

**Строка 50.** Создаём пустой типизированный список результатов.

```dart
    final result = <Anime>[];
```

**Строка 51.** Цикл по всем ID.

```dart
    for (final id in ids) { // Последовательно загружаем сохранённые записи.
```

**Строка 52.** Ждём получение модели для одного ID, прежде чем переходить к следующему.

```dart
      final anime = await byId(id);
```

**Строка 53.** Добавляем только ненулевые модели.

```dart
      if (anime != null) result.add(anime);
```

**Строка 54.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    }
```

**Строка 55.** Возвращаем список отфильтрованных карточек.

```dart
    return result;
```

**Строка 56.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 58.** Запрещаем новые сетевые запросы и закрываем HTTP-клиент.

```dart
  void dispose() { _closed = true; _client.close(); } // Освобождаем сетевые ресурсы.
```

**Строка 59.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
}
```

## lib/library_service.dart

**Строка 1.** Импорт SDK Supabase для доступа к Auth и PostgREST.

```dart
import 'package:supabase_flutter/supabase_flutter.dart'; // Клиент Supabase.
```

**Строка 3.** Класс объединяет операции с личной библиотекой.

```dart
class LibraryService {
```

**Строка 4.** Хранит клиент, полученный извне, а не создаёт второй экземпляр.

```dart
  final SupabaseClient db; // Внедряем клиент через конструктор.
```

**Строка 5.** UUID пользователя, которому соответствует этот экземпляр сервиса.

```dart
  final String userId; // ID сессии, для которой создан сервис.
```

**Строка 6.** Сокращённый конструктор присваивает два поля.

```dart
  LibraryService(this.db, this.userId);
```

**Строка 8.** Приватная дополнительная проверка клиентской сессии.

```dart
  void _checkSession() { // Не выполняем старые операции после смены аккаунта.
```

**Строка 9.** Если текущий пользователь другой или отсутствует, бросаем исключение. Основную защиту обеспечивает серверный RLS.

```dart
    if (db.auth.currentUser?.id != userId) throw StateError('Сессия завершена');
```

**Строка 10.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 12.** Асинхронно возвращаем список ID избранного.

```dart
  Future<List<int>> favorites() async {
```

**Строка 13.** Проверяем текущего владельца сессии.

```dart
    _checkSession();
```

**Строка 14.** SELECT только anime_id из favorites с фильтром владельца.

```dart
    final rows = await db.from('favorites').select('anime_id').eq('user_id', userId)
```

**Строка 15.** ORDER BY created_at DESC, самые свежие записи первыми.

```dart
        .order('created_at', ascending: false);
```

**Строка 16.** map преобразует строку результата в int; toList материализует список.

```dart
    return rows.map((row) => row['anime_id'] as int).toList(); // Строки в список ID.
```

**Строка 17.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 19.** Сохранение/удаление избранного по ID и булевому признаку.

```dart
  Future<void> setFavorite(int id, bool save) async {
```

**Строка 20.** Проверяем сессию.

```dart
    _checkSession();
```

**Строка 21.** При save=true выполняем добавление.

```dart
    if (save) { // Добавляем запись; конфликт означает, что она уже существует.
```

**Строка 22.** upsert отправляет данные в таблицу favorites.

```dart
      await db.from('favorites').upsert({'user_id': userId, 'anime_id': id},
```

**Строка 23.** При конфликте составного ключа пропускаем вставку; дубликат не появится.

```dart
        onConflict: 'user_id,anime_id', ignoreDuplicates: true);
```

**Строка 24.** В противном случае выполняем удаление.

```dart
    } else { // Удаляем ровно одну запись своего пользователя.
```

**Строка 25.** DELETE ограничен текущим владельцем и выбранным аниме.

```dart
      await db.from('favorites').delete().eq('user_id', userId).eq('anime_id', id);
```

**Строка 26.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    }
```

**Строка 27.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 29.** Получение списка подборок; каждая строка — Map.

```dart
  Future<List<Map<String, dynamic>>> collections() async {
```

**Строка 30.** Проверяем сессию.

```dart
    _checkSession();
```

**Строка 31.** Запрашиваем только id и name своих подборок.

```dart
    return await db.from('collections').select('id,name').eq('user_id', userId)
```

**Строка 32.** Сортируем по дате создания, новые сверху.

```dart
        .order('created_at', ascending: false);
```

**Строка 33.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 35.** Асинхронное создание подборки.

```dart
  Future<void> createCollection(String name) async {
```

**Строка 36.** Проверяем сессию.

```dart
    _checkSession();
```

**Строка 37.** INSERT с UUID и очищенным от крайних пробелов названием.

```dart
    await db.from('collections').insert({'user_id': userId, 'name': name.trim()});
```

**Строка 38.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 40.** Переименование по UUID подборки и новому имени.

```dart
  Future<void> renameCollection(String id, String name) async {
```

**Строка 41.** Проверяем сессию.

```dart
    _checkSession();
```

**Строка 42.** UPDATE только столбца name; фильтруем по UUID владельца и подборки.

```dart
    await db.from('collections').update({'name': name.trim()}).eq('user_id', userId).eq('id', id);
```

**Строка 43.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 45.** Удаление одной подборки.

```dart
  Future<void> deleteCollection(String id) async {
```

**Строка 46.** Проверяем сессию.

```dart
    _checkSession();
```

**Строка 47.** DELETE по двум фильтрам; внешний ключ каскадно удалит элементы подборки.

```dart
    await db.from('collections').delete().eq('user_id', userId).eq('id', id);
```

**Строка 48.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 50.** Получаем список аниме внутри выбранной подборки.

```dart
  Future<List<int>> items(String collectionId) async {
```

**Строка 51.** Проверяем сессию.

```dart
    _checkSession();
```

**Строка 52.** Выбираем только ID аниме из таблицы связи.

```dart
    final rows = await db.from('collection_items').select('anime_id')
```

**Строка 53.** Ограничиваем владельца и подборку; сортируем по дате.

```dart
        .eq('user_id', userId).eq('collection_id', collectionId).order('created_at', ascending: false);
```

**Строка 54.** Преобразуем результат в список целых ID.

```dart
    return rows.map((row) => row['anime_id'] as int).toList();
```

**Строка 55.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 57.** Добавление аниме в указанную подборку.

```dart
  Future<void> addItem(String collectionId, int animeId) async {
```

**Строка 58.** Проверяем сессию.

```dart
    _checkSession();
```

**Строка 59.** Начинаем upsert строки связи.

```dart
    await db.from('collection_items').upsert({
```

**Строка 60.** Передаём ID подборки, UUID пользователя и ID аниме. Составной FK проверит принадлежность подборки.

```dart
      'collection_id': collectionId, 'user_id': userId, 'anime_id': animeId,
```

**Строка 61.** Пропускаем конфликт по ключу (collection_id, anime_id).

```dart
    }, onConflict: 'collection_id,anime_id', ignoreDuplicates: true);
```

**Строка 62.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 64.** Удаляем конкретное аниме из подборки, не из избранного.

```dart
  Future<void> removeItem(String collectionId, int animeId) async {
```

**Строка 65.** Проверяем сессию.

```dart
    _checkSession();
```

**Строка 66.** DELETE из таблицы связи с фильтром владельца.

```dart
    await db.from('collection_items').delete().eq('user_id', userId)
```

**Строка 67.** Добавляем фильтр подборки и ID аниме, чтобы удалить только нужную строку.

```dart
        .eq('collection_id', collectionId).eq('anime_id', animeId);
```

**Строка 68.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 69.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
}
```

## lib/auth_page.dart

**Строка 1.** Подключаем стандартные виджеты Material.

```dart
import 'package:flutter/material.dart';
```

**Строка 2.** Подключаем SDK Supabase Auth.

```dart
import 'package:supabase_flutter/supabase_flutter.dart';
```

**Строка 4.** Форма меняет своё состояние: режим, загрузка, видимость пароля.

```dart
class AuthPage extends StatefulWidget {
```

**Строка 5.** Константный конструктор с ключом.

```dart
  const AuthPage({super.key});
```

**Строка 6.** Помечаем переопределение метода или свойства родительского класса.

```dart
  @override
```

**Строка 7.** Flutter создаёт отдельный объект State для формы.

```dart
  State<AuthPage> createState() => _AuthPageState();
```

**Строка 8.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
}
```

**Строка 10.** Класс изменяемого состояния формы.

```dart
class _AuthPageState extends State<AuthPage> {
```

**Строка 11.** GlobalKey связывает Form с функцией validate.

```dart
  final _form = GlobalKey<FormState>(); // Доступ к проверке всех полей формы.
```

**Строка 12.** Контроллер хранит введённый email.

```dart
  final _email = TextEditingController(); // Ввод email.
```

**Строка 13.** Контроллер хранит пароль только в памяти формы.

```dart
  final _password = TextEditingController(); // Ввод пароля.
```

**Строка 14.** Три флага: регистрация выключена, запрос не выполняется, пароль скрыт.

```dart
  bool _register = false, _busy = false, _hidden = true; // Режим, загрузка, видимость.
```

**Строка 15.** Сообщение может отсутствовать, поэтому тип String?.

```dart
  String? _message; // Сообщение пользователю, без технических подробностей.
```

**Строка 17.** Асинхронная обработка нажатия основной кнопки.

```dart
  Future<void> _submit() async {
```

**Строка 18.** При активном запросе или невалидной форме выходим; ! после currentState утверждает, что Form уже построен.

```dart
    if (_busy || !_form.currentState!.validate()) return; // Запрещаем повтор и неверный ввод.
```

**Строка 19.** Показываем загрузку и очищаем предыдущую ошибку.

```dart
    setState(() { _busy = true; _message = null; });
```

**Строка 20.** Получаем интерфейс Auth.

```dart
    final auth = Supabase.instance.client.auth;
```

**Строка 21.** Начинаем обработку возможных исключений.

```dart
    try {
```

**Строка 22.** В режиме регистрации вызываем signUp.

```dart
      if (_register) {
```

**Строка 23.** Передаём очищенный email и пароль как введён; пароль не обрезаем, SDK отправляет HTTPS-запрос.

```dart
        final result = await auth.signUp(email: _email.text.trim(), password: _password.text);
```

**Строка 24.** Если форма уничтожена, прекращаем работу с её состоянием.

```dart
        if (!mounted) return; // Экран мог закрыться во время запроса.
```

**Строка 25.** При подтверждении email сессия обычно не выдаётся немедленно.

```dart
        if (result.session == null) { // Email confirmation включён на сервере.
```

**Строка 26.** Очищаем пароль после регистрации.

```dart
          _password.clear(); // Не держим пароль в поле после регистрации.
```

**Строка 27.** Возвращаем форму входа и даём нейтральную инструкцию подтвердить письмо.

```dart
          setState(() { _register = false; _message = 'Если письмо отправлено, подтвердите email в браузере и войдите.'; });
```

**Строка 28.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
        }
```

**Строка 29.** Иначе выполняем обычный вход.

```dart
      } else {
```

**Строка 30.** Supabase проверяет email и пароль и выдаёт сессию при успехе.

```dart
        await auth.signInWithPassword(email: _email.text.trim(), password: _password.text);
```

**Строка 31.** Комментарий для читателя: AuthGate откроет каталог после события успешного входа.

```dart
        // AuthGate откроет каталог после события успешного входа.
```

**Строка 32.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
      }
```

**Строка 33.** Перехватываем исключения, не показывая сырые ошибки и не раскрывая существование аккаунта.

```dart
    } catch (_) {
```

**Строка 34.** Если виджет жив, выводим безопасное общее сообщение.

```dart
      if (mounted) setState(() { _message = 'Не удалось выполнить запрос. Проверьте данные, подтверждение email и сеть.'; });
```

**Строка 35.** finally выполняется и при исключении.

```dart
    } finally {
```

**Строка 36.** Снимаем флаг загрузки, только если виджет ещё в дереве.

```dart
      if (mounted) setState(() { _busy = false; });
```

**Строка 37.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    }
```

**Строка 38.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 40.** Помечаем переопределение метода или свойства родительского класса.

```dart
  @override
```

**Строка 41.** Освобождаем оба контроллера и вызываем родительский dispose.

```dart
  void dispose() { _email.dispose(); _password.dispose(); super.dispose(); } // Освобождаем контроллеры.
```

**Строка 43.** Помечаем переопределение метода или свойства родительского класса.

```dart
  @override
```

**Строка 44.** Построение UI формы.

```dart
  Widget build(BuildContext context) {
```

**Строка 45.** Scaffold → SafeArea → Center → прокрутка; форма не обрежется при открытии клавиатуры.

```dart
    return Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(
```

**Строка 46.** Отступ 28 логических пикселей.

```dart
      padding: const EdgeInsets.all(28),
```

**Строка 47.** Ограничиваем ширину формы на широком экране.

```dart
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440),
```

**Строка 48.** Связываем форму с GlobalKey; вертикальные элементы растягиваем по ширине.

```dart
        child: Form(key: _form, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
```

**Строка 49.** Фиолетовая иконка-знак приложения.

```dart
          const Icon(Icons.auto_awesome, size: 64, color: Color(0xFFB49AFF)),
```

**Строка 50.** Промежуток 18.

```dart
          const SizedBox(height: 18),
```

**Строка 51.** Крупный центрированный логотип, насыщенный шрифт и межбуквенный интервал.

```dart
          const Text('ANIVERSE', textAlign: TextAlign.center, style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: 4)),
```

**Строка 52.** Промежуток 8.

```dart
          const SizedBox(height: 8),
```

**Строка 53.** Текст меняется в зависимости от режима регистрации.

```dart
          Text(_register ? 'Создайте свою аниме-вселенную' : 'Ваши любимые истории ждут', textAlign: TextAlign.center),
```

**Строка 54.** Промежуток перед полями.

```dart
          const SizedBox(height: 32),
```

**Строка 55.** Поле email: контроллер, отключение при загрузке, email-клавиатура.

```dart
          TextFormField(controller: _email, enabled: !_busy, keyboardType: TextInputType.emailAddress,
```

**Строка 56.** Отключаем автокоррекцию, добавляем подпись и иконку конверта.

```dart
            autocorrect: false, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline)),
```

**Строка 57.** Регулярное выражение проверяет базовую структуру email; null означает успешную проверку, не доказательство владения адресом.

```dart
            validator: (value) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value?.trim() ?? '') ? null : 'Введите корректный email'),
```

**Строка 58.** Расстояние между полями.

```dart
          const SizedBox(height: 14),
```

**Строка 59.** Поле пароля; obscureText скрывает ввод.

```dart
          TextFormField(controller: _password, enabled: !_busy, obscureText: _hidden,
```

**Строка 60.** Отключаем автокоррекцию и подсказки клавиатуры для пароля.

```dart
            autocorrect: false, enableSuggestions: false,
```

**Строка 61.** Оформление поля и значок замка.

```dart
            decoration: InputDecoration(labelText: 'Пароль', prefixIcon: const Icon(Icons.lock_outline),
```

**Строка 62.** Кнопка глаза инвертирует _hidden через setState и выбирает соответствующую иконку.

```dart
              suffixIcon: IconButton(onPressed: () => setState(() => _hidden = !_hidden), icon: Icon(_hidden ? Icons.visibility_off : Icons.visibility))),
```

**Строка 63.** При регистрации минимум 12 символов, при входе проверяем непустое значение; сервер должен проверять свои правила.

```dart
            validator: (value) => (value ?? '').length < (_register ? 12 : 1) ? 'Введите пароль${_register ? " (от 12 символов)" : ""}' : null),
```

**Строка 64.** Отступ перед сообщением и кнопкой.

```dart
          const SizedBox(height: 24),
```

**Строка 65.** Collection-if показывает сообщение только при ненулевом значении.

```dart
          if (_message != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(_message!)),
```

**Строка 66.** Основная кнопка: null отключает нажатие во время запроса, иначе вызывается _submit.

```dart
          FilledButton(onPressed: _busy ? null : _submit, child: Padding(padding: const EdgeInsets.all(14),
```

**Строка 67.** Во время запроса показывает индикатор, иначе текст текущего режима.

```dart
            child: _busy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)) : Text(_register ? 'Создать аккаунт' : 'Войти'))),
```

**Строка 68.** Вторая кнопка переключает режим, очищает ошибку и пароль, возвращает скрытый ввод.

```dart
          TextButton(onPressed: _busy ? null : () { setState(() { _register = !_register; _message = null; _hidden = true; }); _password.clear(); },
```

**Строка 69.** Текст второй кнопки зависит от режима.

```dart
            child: Text(_register ? 'Уже есть аккаунт? Войти' : 'Нет аккаунта? Зарегистрироваться')),
```

**Строка 70.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
        ])),
```

**Строка 71.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
      ),
```

**Строка 72.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    ))));
```

**Строка 73.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 74.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
}
```

## lib/home_page.dart

**Строка 1.** Импорт Material UI.

```dart
import 'package:flutter/material.dart';
```

**Строка 2.** Импорт Supabase для получения клиента и выхода.

```dart
import 'package:supabase_flutter/supabase_flutter.dart';
```

**Строка 3.** Импорт модели Anime.

```dart
import 'anime.dart';
```

**Строка 4.** Импорт сервиса каталога.

```dart
import 'anime_api.dart';
```

**Строка 5.** Импорт сервиса личной библиотеки.

```dart
import 'library_service.dart';
```

**Строка 7.** Главный экран меняет вкладки, результаты и данные.

```dart
class HomePage extends StatefulWidget {
```

**Строка 8.** UUID текущего аккаунта передаётся из AuthGate.

```dart
  final String userId; // Владелец данных текущей сессии.
```

**Строка 9.** Конструктор требует UUID.

```dart
  const HomePage({super.key, required this.userId});
```

**Строка 10.** Помечаем переопределение метода или свойства родительского класса.

```dart
  @override
```

**Строка 11.** Создаём объект состояния HomePage.

```dart
  State<HomePage> createState() => _HomePageState();
```

**Строка 12.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
}
```

**Строка 14.** Класс состояния закрытого интерфейса.

```dart
class _HomePageState extends State<HomePage> {
```

**Строка 15.** Создаём один API-сервис на время жизни экрана.

```dart
  final _api = AnimeApi(); // Сетевой сервис и кэш принадлежат этому экрану.
```

**Строка 16.** late final: сервис БД будет инициализирован в initState, только один раз.

```dart
  late final LibraryService _library;
```

**Строка 17.** Контроллер текста поиска.

```dart
  final _search = TextEditingController();
```

**Строка 18.** Future каталога с типизированными моделями.

```dart
  late Future<List<Anime>> _catalog; // Future создаётся вне build().
```

**Строка 19.** Future списка ID избранного.

```dart
  late Future<List<int>> _favorites;
```

**Строка 20.** Future списка строк подборок.

```dart
  late Future<List<Map<String, dynamic>>> _collections;
```

**Строка 21.** Начальная вкладка 0 и страница 1.

```dart
  int _tab = 0, _page = 1;
```

**Строка 22.** Пустой поисковый запрос означает популярное аниме.

```dart
  String _query = '';
```

**Строка 23.** Флаги записи в БД и загрузки каталога.

```dart
  bool _busy = false, _catalogBusy = false;
```

**Строка 25.** Помечаем переопределение метода или свойства родительского класса.

```dart
  @override
```

**Строка 26.** Метод начальной инициализации State.

```dart
  void initState() {
```

**Строка 27.** Вызов родительского initState.

```dart
    super.initState();
```

**Строка 28.** Передаём текущий клиент и UUID в сервис БД.

```dart
    _library = LibraryService(Supabase.instance.client, widget.userId);
```

**Строка 29.** Запускаем загрузку первой страницы каталога.

```dart
    _catalog = _watched(_api.catalog('', 1));
```

**Строка 30.** Запускаем чтение избранного.

```dart
    _favorites = _watched(_library.favorites());
```

**Строка 31.** Запускаем чтение подборок.

```dart
    _collections = _watched(_library.collections());
```

**Строка 32.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 34.** Помечаем переопределение метода или свойства родительского класса.

```dart
  @override
```

**Строка 35.** Освобождаем контроллер, закрываем HTTP-сервис и завершаем State.

```dart
  void dispose() { _search.dispose(); _api.dispose(); super.dispose(); }
```

**Строка 37.** Комментарий для читателя: Future может завершиться до открытия вкладки. Подписка гасит необработанную

```dart
  // Future может завершиться до открытия вкладки. Подписка гасит необработанную
```

**Строка 38.** Комментарий для читателя: ошибку, но оригинальный Future всё равно передаёт её FutureBuilder.

```dart
  // ошибку, но оригинальный Future всё равно передаёт её FutureBuilder.
```

**Строка 39.** Обобщённый вспомогательный метод принимает Future любого типа T.

```dart
  Future<T> _watched<T>(Future<T> future) {
```

**Строка 40.** Подписка с пустыми обработчиками предотвращает необработанную ошибку до открытия вкладки.

```dart
    future.then<void>((_) {}, onError: (Object e, StackTrace s) {});
```

**Строка 41.** Возвращаем исходный Future, чтобы FutureBuilder всё равно мог получить его результат или ошибку.

```dart
    return future;
```

**Строка 42.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 44.** Метод показа краткого сообщения.

```dart
  void _notice(String text) { // Общий метод показа уведомлений.
```

**Строка 45.** Не обращаемся к контексту уничтоженного виджета.

```dart
    if (!mounted) return;
```

**Строка 46.** Находим ScaffoldMessenger и показываем SnackBar с текстом.

```dart
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
```

**Строка 47.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 49.** Загрузка страницы; необязательные именованные параметры для нового поиска и номера страницы.

```dart
  Future<void> _loadCatalog({bool newSearch = false, int? page}) async {
```

**Строка 50.** Не создаём запрос, пока предыдущий поиск выполняется.

```dart
    if (_catalogBusy) return;
```

**Строка 51.** Просим Flutter перестроить экран после изменения состояния.

```dart
    setState(() {
```

**Строка 52.** Помечаем каталог занятым.

```dart
      _catalogBusy = true;
```

**Строка 53.** Новый поиск закрывает клавиатуру, считывает строку и возвращает страницу к первой.

```dart
      if (newSearch) { FocusScope.of(context).unfocus(); _query = _search.text.trim(); _page = 1; }
```

**Строка 54.** Если передан номер страницы, присваиваем его.

```dart
      if (page != null) _page = page;
```

**Строка 55.** Создаём Future с текущим запросом и страницей.

```dart
      _catalog = _watched(_api.catalog(_query, _page));
```

**Строка 56.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    });
```

**Строка 57.** Ждём завершения; FutureBuilder самостоятельно показывает ошибку.

```dart
    try { await _catalog; } catch (_) { /* Ошибка отображается в FutureBuilder. */ }
```

**Строка 58.** В любом случае сбрасываем флаг загрузки, если State ещё жив.

```dart
    finally { if (mounted) setState(() => _catalogBusy = false); }
```

**Строка 59.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 61.** Универсальный метод записи принимает функцию, возвращающую Future<void>, и сообщает об успехе bool.

```dart
  Future<bool> _write(Future<void> Function() operation) async {
```

**Строка 62.** Отклоняем повторные операции и операции уничтоженного экрана.

```dart
    if (_busy || !mounted) return false;
```

**Строка 63.** Блокируем кнопки на время записи.

```dart
    setState(() => _busy = true);
```

**Строка 64.** Начинаем try-блок.

```dart
    try {
```

**Строка 65.** Ждём подтверждения сервером перед изменением отображаемых данных.

```dart
      await operation(); // Ждём подтверждения сервера, а не обновляем UI заранее.
```

**Строка 66.** Если экран закрыт, прекращаем обновления UI.

```dart
      if (!mounted) return false;
```

**Строка 67.** Запускаем новое чтение избранного и подборок после успешной записи.

```dart
      setState(() { _favorites = _watched(_library.favorites()); _collections = _watched(_library.collections()); });
```

**Строка 68.** Возвращаем true как результат успеха.

```dart
      return true;
```

**Строка 69.** Перехватываем исключение записи.

```dart
    } catch (_) {
```

**Строка 70.** Показываем нейтральное сообщение без SQL-подробностей.

```dart
      _notice('Не удалось сохранить изменения. Попробуйте ещё раз.');
```

**Строка 71.** Возвращаем false.

```dart
      return false;
```

**Строка 72.** finally гарантирует снятие блокировки.

```dart
    } finally {
```

**Строка 73.** При живом State снова разрешаем операции.

```dart
      if (mounted) setState(() => _busy = false);
```

**Строка 74.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    }
```

**Строка 75.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 77.** Диалог имени возвращает String?; initial позволяет использовать его и для переименования.

```dart
  Future<String?> _askName({String initial = ''}) async {
```

**Строка 78.** Локальная переменная хранит текст до закрытия диалога.

```dart
    String name = initial; // Локальное значение, контроллер не требуется.
```

**Строка 79.** showDialog открывает AlertDialog во вложенном Navigator; возвращает выбранное значение.

```dart
    return showDialog<String>(context: context, useRootNavigator: false, builder: (ctx) => AlertDialog(
```

**Строка 80.** Заголовок зависит от наличия исходного имени.

```dart
      title: Text(initial.isEmpty ? 'Новая подборка' : 'Переименовать'),
```

**Строка 81.** Поле имени с текущим значением, лимитом 60 символов и фокусом.

```dart
      content: TextFormField(initialValue: initial, maxLength: 60, autofocus: true,
```

**Строка 82.** onChanged сохраняет текст локально, decoration добавляет подпись.

```dart
        onChanged: (value) => name = value, decoration: const InputDecoration(labelText: 'Название')),
```

**Строка 83.** Кнопка отмены закрывает диалог без результата.

```dart
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
```

**Строка 84.** Кнопка сохранения проверяет непустое имя и возвращает его через Navigator.pop.

```dart
        FilledButton(onPressed: () { if (name.trim().isNotEmpty) Navigator.pop(ctx, name.trim()); }, child: const Text('Сохранить'))],
```

**Строка 85.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    ));
```

**Строка 86.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 88.** Метод создания новой подборки.

```dart
  Future<void> _newCollection() async {
```

**Строка 89.** Ждём введённое имя или null при отмене.

```dart
    final name = await _askName();
```

**Строка 90.** При ненулевом имени и живом State вызываем INSERT через _write.

```dart
    if (name != null && mounted) await _write(() => _library.createCollection(name));
```

**Строка 91.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 93.** Метод выбора подборки для конкретного аниме.

```dart
  Future<void> _addToCollection(Anime anime) async {
```

**Строка 94.** Обрабатываем ошибки чтения и выбора.

```dart
    try {
```

**Строка 95.** Получаем актуальные подборки с сервера.

```dart
      final lists = await _library.collections();
```

**Строка 96.** Проверяем, не закрыт ли экран.

```dart
      if (!mounted) return;
```

**Строка 97.** Нижняя модальная панель возвращает UUID выбранной подборки.

```dart
      final id = await showModalBottomSheet<String>(context: context, builder: (ctx) => SafeArea(child: Column(
```

**Строка 98.** Колонка занимает необходимую высоту и принимает список дочерних виджетов.

```dart
        mainAxisSize: MainAxisSize.min, children: [
```

**Строка 99.** Заголовок панели с отступом.

```dart
          const Padding(padding: EdgeInsets.all(16), child: Text('Добавить в подборку')),
```

**Строка 100.** Если списков ещё нет, объясняем, где их создать.

```dart
          if (lists.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('Сначала создайте подборку во вкладке «Подборки».')),
```

**Строка 101.** Flexible ограничивает прокручиваемый список; collection-for строит строки из данных.

```dart
          Flexible(child: ListView(shrinkWrap: true, children: [for (final row in lists) ListTile(
```

**Строка 102.** Иконка папки и название конкретной подборки.

```dart
            leading: const Icon(Icons.folder_outlined), title: Text(row['name'] as String),
```

**Строка 103.** Тап закрывает панель, возвращая UUID выбранной строки.

```dart
            onTap: () => Navigator.pop(ctx, row['id'] as String))])),
```

**Строка 104.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
        ],
```

**Строка 105.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
      )));
```

**Строка 106.** После выбора сохраняем связь аниме с подборкой; при успехе показываем уведомление.

```dart
      if (id != null && mounted && await _write(() => _library.addItem(id, anime.id))) _notice('Добавлено в подборку');
```

**Строка 107.** Перехватываем ошибки и сообщаем о невозможности загрузить подборки.

```dart
    } catch (_) { _notice('Не удалось загрузить подборки'); }
```

**Строка 108.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 110.** Комментарий для читателя: Полноценная страница деталей внутри стека текущего аккаунта.

```dart
  // Полноценная страница деталей внутри стека текущего аккаунта.
```

**Строка 111.** Метод открытия страницы деталей с объектом Anime.

```dart
  Future<void> _details(Anime anime) async {
```

**Строка 112.** Navigator.push добавляет новый MaterialPageRoute в закрытый стек.

```dart
    await Navigator.of(context).push(MaterialPageRoute<void>(
```

**Строка 113.** Строим отдельный Scaffold с AppBar и кнопкой возврата, создаваемой Navigator.

```dart
      builder: (ctx) => Scaffold(appBar: AppBar(title: const Text('Об аниме')),
```

**Строка 114.** SafeArea защищает от системных областей; ListView позволяет прокручивать описание.

```dart
        body: SafeArea(child: ListView(padding: const EdgeInsets.all(24), children: [
```

**Строка 115.** Центрируем постер, ограничиваем размеры и скругляем углы.

```dart
          Center(child: ClipRRect(borderRadius: BorderRadius.circular(22), child: SizedBox(height: 280, width: 195, child: Poster(anime: anime)))),
```

**Строка 116.** Вертикальный промежуток.

```dart
          const SizedBox(height: 20),
```

**Строка 117.** Показываем название, берём стиль из текущей темы через BuildContext и делаем его жирным.

```dart
          Text(anime.title, style: Theme.of(ctx).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
```

**Строка 118.** Вертикальный промежуток.

```dart
          const SizedBox(height: 10),
```

**Строка 119.** Wrap переносит chips на следующую строку; год, оценка и эпизоды выводятся с заглушкой для null.

```dart
          Wrap(spacing: 8, runSpacing: 8, children: [Chip(label: Text('${anime.year ?? "—"}')), Chip(label: Text('★ ${anime.score ?? "—"}')), Chip(label: Text('${anime.episodes ?? "—"} эп.'))]),
```

**Строка 120.** Показываем все жанры и добавляем отступ.

```dart
          Text(anime.genres), const SizedBox(height: 18),
```

**Строка 121.** Кнопка закрывает детали и открывает выбор подборки.

```dart
          FilledButton.icon(onPressed: () { Navigator.pop(ctx); _addToCollection(anime); }, icon: const Icon(Icons.playlist_add), label: const Text('В подборку')),
```

**Строка 122.** Отступ и заголовок раздела описания.

```dart
          const SizedBox(height: 20), const Text('Описание', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
```

**Строка 123.** Отступ и текст описания, полученный из API.

```dart
          const SizedBox(height: 8), Text(anime.synopsis),
```

**Строка 124.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
        ])),
```

**Строка 125.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
      ),
```

**Строка 126.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    ));
```

**Строка 127.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 129.** Общий построитель сетки принимает модели, ID избранного, необязательный UUID подборки и callback обновления.

```dart
  Widget _grid(List<Anime> anime, List<int> saved, {String? collectionId, VoidCallback? refresh}) {
```

**Строка 130.** При пустом списке показываем нейтральное сообщение.

```dart
    if (anime.isEmpty) return const Center(child: Text('Здесь пока ничего нет'));
```

**Строка 131.** GridView.builder лениво создаёт прокручиваемую сетку с отступами.

```dart
    return GridView.builder(padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
```

**Строка 132.** Количество колонок зависит от ширины; карточки высотой 310, интервал 12.

```dart
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 215, mainAxisExtent: 310, crossAxisSpacing: 12, mainAxisSpacing: 12),
```

**Строка 133.** Количество карточек равно числу моделей.

```dart
      itemCount: anime.length,
```

**Строка 134.** Функция построения каждой карточки получает индекс.

```dart
      itemBuilder: (context, index) {
```

**Строка 135.** Выбираем модель текущего элемента списка.

```dart
        final a = anime[index];
```

**Строка 136.** Передаём модель, признак избранного через contains и флаг занятости.

```dart
        return AnimeCard(anime: a, saved: saved.contains(a.id), busy: _busy,
```

**Строка 137.** Передаём callback, открывающий детали только при нажатии.

```dart
          onOpen: () => _details(a),
```

**Строка 138.** Меняем сохранённость на противоположную через БД; ?.call вызывает необязательное обновление.

```dart
          onFavorite: () async { await _write(() => _library.setFavorite(a.id, !saved.contains(a.id))); refresh?.call(); },
```

**Строка 139.** В каталоге кнопка добавляет в подборку, внутри подборки — удаляет из неё.

```dart
          onCollection: collectionId == null ? () => _addToCollection(a) : () async {
```

**Строка 140.** При успешном удалении обновляем локальный список подборки.

```dart
            if (await _write(() => _library.removeItem(collectionId, a.id))) refresh?.call();
```

**Строка 141.** removeMode выбирает иконку удаления вместо добавления.

```dart
          }, removeMode: collectionId != null);
```

**Строка 142.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
      });
```

**Строка 143.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 145.** Построитель вкладки каталога возвращает вертикальный список блоков.

```dart
  Widget _catalogTab(List<int> saved) => Column(children: [
```

**Строка 146.** Отступы вокруг вводной области и колонки с выравниванием в начале.

```dart
    Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
```

**Строка 147.** Маленькая брендовая надпись цветом темы с межбуквенным интервалом.

```dart
      Text('ТВОЙ МИР АНИМЕ', style: TextStyle(color: Theme.of(context).colorScheme.primary, letterSpacing: 2, fontSize: 12)),
```

**Строка 148.** Крупный заголовок;   означает перенос строки.

```dart
      const Text('Найди свою следующую\nисторию.', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
```

**Строка 149.** Промежуток перед поиском.

```dart
      const SizedBox(height: 16),
```

**Строка 150.** Поле поиска с ограничением длины 100; Enter запускает запрос.

```dart
      TextField(controller: _search, maxLength: 100, onSubmitted: (_) => _loadCatalog(newSearch: true),
```

**Строка 151.** Оформление поиска, скрытие счётчика символов и иконка лупы.

```dart
        decoration: InputDecoration(counterText: '', hintText: 'Поиск по названию', prefixIcon: const Icon(Icons.search),
```

**Строка 152.** Стрелка запускает тот же поиск, что и Enter.

```dart
          suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward), onPressed: () => _loadCatalog(newSearch: true)))),
```

**Строка 153.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    ])),
```

**Строка 154.** Expanded выделяет оставшееся пространство для FutureBuilder каталога.

```dart
    Expanded(child: FutureBuilder<List<Anime>>(future: _catalog, builder: (context, s) {
```

**Строка 155.** До завершения запроса показываем индикатор.

```dart
      if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
```

**Строка 156.** При ошибке показываем кнопку повтора текущего запроса.

```dart
      if (s.hasError) return ErrorPanel(onRetry: () => _loadCatalog());
```

**Строка 157.** При успехе передаём модели в сетку; null заменяем пустым списком.

```dart
      return _grid(s.data ?? [], saved);
```

**Строка 158.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    })),
```

**Строка 159.** Горизонтальная панель переключения страниц.

```dart
    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
```

**Строка 160.** Назад доступно не на первой странице и только вне загрузки.

```dart
      IconButton(onPressed: !_catalogBusy && _page > 1 ? () => _loadCatalog(page: _page - 1) : null, icon: const Icon(Icons.chevron_left)),
```

**Строка 161.** Отображаем номер страницы и кнопку следующей; во время загрузки кнопка отключена.

```dart
      Text('Страница $_page'), IconButton(onPressed: _catalogBusy ? null : () => _loadCatalog(page: _page + 1), icon: const Icon(Icons.chevron_right)),
```

**Строка 162.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    ]),
```

**Строка 163.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  ]);
```

**Строка 165.** Вкладка подборок строится по Future списка строк БД.

```dart
  Widget _collectionsTab(List<int> saved) => FutureBuilder<List<Map<String, dynamic>>>(future: _collections, builder: (context, s) {
```

**Строка 166.** Показываем индикатор до окончания чтения.

```dart
    if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
```

**Строка 167.** При ошибке разрешаем повторное чтение.

```dart
    if (s.hasError) return ErrorPanel(onRetry: () => setState(() => _collections = _watched(_library.collections())));
```

**Строка 168.** Используем полученные строки либо пустой список.

```dart
    final rows = s.data ?? [];
```

**Строка 169.** Создаём вертикальный прокручиваемый список.

```dart
    return ListView(padding: const EdgeInsets.all(16), children: [
```

**Строка 170.** Кнопка создания подборки, заблокированная при записи.

```dart
      FilledButton.icon(onPressed: _busy ? null : _newCollection, icon: const Icon(Icons.add), label: const Text('Создать подборку')),
```

**Строка 171.** Отступ перед списком.

```dart
      const SizedBox(height: 16),
```

**Строка 172.** Подсказка для пустого списка.

```dart
      if (rows.isEmpty) const Text('Создайте свою первую подборку'),
```

**Строка 173.** Collection-for создаёт карточку ListTile для каждой подборки с иконкой и названием.

```dart
      for (final row in rows) Card(child: ListTile(leading: const Icon(Icons.collections_bookmark_outlined), title: Text(row['name'] as String),
```

**Строка 174.** Тап открывает содержимое выбранной подборки по UUID.

```dart
        onTap: () => _openCollection(row['id'] as String, row['name'] as String),
```

**Строка 175.** Меню действий передаёт выбранное строковое значение в async callback.

```dart
        trailing: PopupMenuButton<String>(onSelected: (action) async {
```

**Строка 176.** Читаем UUID текущей подборки.

```dart
          final id = row['id'] as String;
```

**Строка 177.** Для rename открываем диалог с прежним именем, проверяем результат и сохраняем новое имя.

```dart
          if (action == 'rename') { final name = await _askName(initial: row['name'] as String); if (name != null && mounted) await _write(() => _library.renameCollection(id, name)); }
```

**Строка 178.** При delete требуется отдельное подтверждение.

```dart
          if (action == 'delete') {
```

**Строка 179.** Диалог возвращает true для удаления и false для отмены; сообщает, что избранное сохранится.

```dart
            final yes = await showDialog<bool>(context: context, useRootNavigator: false, builder: (ctx) => AlertDialog(title: const Text('Удалить подборку?'), content: const Text('Избранное не будет удалено.'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Удалить'))]));
```

**Строка 180.** Только при подтверждении и живом State выполняем удаление через сервис.

```dart
            if (yes == true && mounted) await _write(() => _library.deleteCollection(id));
```

**Строка 181.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
          }
```

**Строка 182.** Два пункта меню: переименовать и удалить.

```dart
        }, itemBuilder: (_) => const [PopupMenuItem(value: 'rename', child: Text('Переименовать')), PopupMenuItem(value: 'delete', child: Text('Удалить'))]),
```

**Строка 183.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
      )),
```

**Строка 184.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    ]);
```

**Строка 185.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  });
```

**Строка 187.** Открываем содержимое конкретной подборки.

```dart
  Future<void> _openCollection(String id, String name) async {
```

**Строка 188.** Комментарий для читателя: Future сохраняется вне builder; после операции загружается вновь.

```dart
    // Future сохраняется вне builder; после операции загружается вновь.
```

**Строка 189.** Сначала читаем список ID, затем преобразуем ID в модели API; Future хранится вне builder.

```dart
    var future = _watched(_library.items(id).then(_api.resolve));
```

**Строка 190.** Модальная панель с прокруткой и безопасной областью.

```dart
    await showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (ctx) => SafeArea(
```

**Строка 191.** Высота 90% области; StatefulBuilder позволяет обновлять только открытую панель.

```dart
      child: FractionallySizedBox(heightFactor: .9, child: StatefulBuilder(builder: (ctx, localSetState) {
```

**Строка 192.** Локальная функция обновляет Future содержимого, если контекст ещё смонтирован.

```dart
        void refresh() { if (ctx.mounted) localSetState(() => future = _watched(_library.items(id).then(_api.resolve))); }
```

**Строка 193.** Колонка с заголовком подборки и отступами.

```dart
        return Column(children: [Padding(padding: const EdgeInsets.all(16), child: Text(name, style: Theme.of(ctx).textTheme.headlineSmall)),
```

**Строка 194.** FutureBuilder получает модели в выделенном пространстве.

```dart
          Expanded(child: FutureBuilder<List<Anime>>(future: future, builder: (ctx, s) {
```

**Строка 195.** До завершения — индикатор.

```dart
            if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
```

**Строка 196.** При ошибке — повторная загрузка.

```dart
            if (s.hasError) return ErrorPanel(onRetry: refresh);
```

**Строка 197.** Дополнительный FutureBuilder получает актуальные ID избранного для отображения сердечек.

```dart
            return FutureBuilder<List<int>>(future: _favorites, builder: (ctx, f) {
```

**Строка 198.** Пока избранное читается, показываем индикатор.

```dart
              if (f.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
```

**Строка 199.** При ошибке не показываем недостоверное состояние лайков.

```dart
              if (f.hasError) return const Center(child: Text('Не удалось загрузить избранное'));
```

**Строка 200.** Строим сетку в режиме подборки с callback локального обновления.

```dart
              return _grid(s.data ?? [], f.data ?? [], collectionId: id, refresh: refresh);
```

**Строка 201.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
            });
```

**Строка 202.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
          })),
```

**Строка 203.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
        ]);
```

**Строка 204.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
      })),
```

**Строка 205.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    ));
```

**Строка 206.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 208.** Помечаем переопределение метода или свойства родительского класса.

```dart
  @override
```

**Строка 209.** Основной метод build возвращает Scaffold.

```dart
  Widget build(BuildContext context) => Scaffold(
```

**Строка 210.** AppBar с логотипом и кнопкой выхода; signOut завершает сессию, ошибки обработаны.

```dart
    appBar: AppBar(title: const Text('ANIVERSE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 3)), actions: [IconButton(onPressed: _busy ? null : () async { try { await Supabase.instance.client.auth.signOut(); } catch (_) { _notice('Не удалось выйти'); } }, icon: const Icon(Icons.logout), tooltip: 'Выйти')]),
```

**Строка 211.** Основной интерфейс ждёт чтения избранного, чтобы не отображать ошибочные статусы.

```dart
    body: SafeArea(child: FutureBuilder<List<int>>(future: _favorites, builder: (context, f) {
```

**Строка 212.** До чтения избранного показываем индикатор.

```dart
      if (f.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
```

**Строка 213.** При ошибке показываем кнопку повторного чтения.

```dart
      if (f.hasError) return ErrorPanel(onRetry: () => setState(() => _favorites = _watched(_library.favorites())));
```

**Строка 214.** Извлекаем ID или пустой список.

```dart
      final saved = f.data ?? [];
```

**Строка 215.** Нулевая вкладка — каталог.

```dart
      if (_tab == 0) return _catalogTab(saved);
```

**Строка 216.** Первая вкладка — SavedGrid; ключ зависит от списка ID, изменение списка создаёт новый Future загрузки.

```dart
      if (_tab == 1) return SavedGrid(key: ValueKey(saved.join(',')), api: _api, ids: saved, builder: (data) => _grid(data, saved));
```

**Строка 217.** Вторая вкладка — подборки.

```dart
      if (_tab == 2) return _collectionsTab(saved);
```

**Строка 218.** Иначе показываем профиль: центрированная колонка с отступом.

```dart
      return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
```

**Строка 219.** Иконка аккаунта и расстояние до текста.

```dart
        const Icon(Icons.account_circle_outlined, size: 88), const SizedBox(height: 16),
```

**Строка 220.** Показываем email текущего пользователя, при null — пустую строку.

```dart
        Text(Supabase.instance.client.auth.currentUser?.email ?? '', textAlign: TextAlign.center),
```

**Строка 221.** Число сохранённых аниме получаем из длины списка ID.

```dart
        Text('В избранном: ${saved.length}'),
```

**Строка 222.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
      ])));
```

**Строка 223.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    })),
```

**Строка 224.** NavigationBar Material 3 хранит выбранный индекс и обновляет его через setState.

```dart
    bottomNavigationBar: NavigationBar(selectedIndex: _tab, onDestinationSelected: (index) => setState(() => _tab = index), destinations: const [
```

**Строка 225.** Вкладка каталога с иконкой компаса.

```dart
      NavigationDestination(icon: Icon(Icons.explore_outlined), label: 'Каталог'),
```

**Строка 226.** Вкладка избранного с сердцем.

```dart
      NavigationDestination(icon: Icon(Icons.favorite_border), label: 'Избранное'),
```

**Строка 227.** Вкладка подборок с закладками.

```dart
      NavigationDestination(icon: Icon(Icons.collections_bookmark_outlined), label: 'Подборки'),
```

**Строка 228.** Вкладка профиля.

```dart
      NavigationDestination(icon: Icon(Icons.person_outline), label: 'Профиль'),
```

**Строка 229.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    ]),
```

**Строка 230.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  );
```

**Строка 231.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
}
```

**Строка 233.** Комментарий для читателя: Отдельный StatefulWidget не пересоздаёт сетевой Future при каждом build().

```dart
// Отдельный StatefulWidget не пересоздаёт сетевой Future при каждом build().
```

**Строка 234.** Отдельный изменяемый виджет для сохранённых карточек.

```dart
class SavedGrid extends StatefulWidget {
```

**Строка 235.** Принимает сервис, список ID и функцию построения результата.

```dart
  final AnimeApi api; final List<int> ids; final Widget Function(List<Anime>) builder;
```

**Строка 236.** Конструктор требует все три аргумента и принимает ключ.

```dart
  const SavedGrid({super.key, required this.api, required this.ids, required this.builder});
```

**Строка 237.** Помечаем переопределение метода или свойства родительского класса.

```dart
  @override
```

**Строка 238.** Создаёт состояние SavedGrid.

```dart
  State<SavedGrid> createState() => _SavedGridState();
```

**Строка 239.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
}
```

**Строка 240.** Класс состояния виджета сохранённых карточек.

```dart
class _SavedGridState extends State<SavedGrid> {
```

**Строка 241.** Future будет установлен в initState.

```dart
  late Future<List<Anime>> _data;
```

**Строка 242.** Помечаем переопределение метода или свойства родительского класса.

```dart
  @override
```

**Строка 243.** Один раз загружаем модели по переданным ID.

```dart
  void initState() { super.initState(); _data = widget.api.resolve(widget.ids); }
```

**Строка 244.** Помечаем переопределение метода или свойства родительского класса.

```dart
  @override
```

**Строка 245.** FutureBuilder отображает результат.

```dart
  Widget build(BuildContext context) => FutureBuilder<List<Anime>>(future: _data, builder: (context, s) {
```

**Строка 246.** До завершения загрузки показывает индикатор.

```dart
    if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
```

**Строка 247.** При ошибке кнопка повторяет разрешение ID и обновляет Future.

```dart
    if (s.hasError) return ErrorPanel(onRetry: () => setState(() => _data = widget.api.resolve(widget.ids)));
```

**Строка 248.** Вызывает переданный родителем builder со списком моделей.

```dart
    return widget.builder(s.data ?? []);
```

**Строка 249.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  });
```

**Строка 250.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
}
```

**Строка 252.** Повторно используемый статический виджет ошибки.

```dart
class ErrorPanel extends StatelessWidget {
```

**Строка 253.** VoidCallback — функция без параметров и возвращаемого значения.

```dart
  final VoidCallback onRetry;
```

**Строка 254.** Конструктор требует обработчик повтора.

```dart
  const ErrorPanel({super.key, required this.onRetry});
```

**Строка 255.** Помечаем переопределение метода или свойства родительского класса.

```dart
  @override
```

**Строка 256.** Строим центрированную компактную колонку.

```dart
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
```

**Строка 257.** Иконка ошибки сети, сообщение и кнопка повторного запроса.

```dart
    const Icon(Icons.cloud_off, size: 44), const Text('Не удалось загрузить данные'), TextButton(onPressed: onRetry, child: const Text('Повторить')),
```

**Строка 258.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  ]));
```

**Строка 259.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
}
```

**Строка 261.** Виджет постера не хранит собственного изменяемого состояния.

```dart
class Poster extends StatelessWidget {
```

**Строка 262.** Получает модель аниме.

```dart
  final Anime anime;
```

**Строка 263.** Конструктор требует модель.

```dart
  const Poster({super.key, required this.anime});
```

**Строка 264.** Помечаем переопределение метода или свойства родительского класса.

```dart
  @override
```

**Строка 265.** Метод построения постера.

```dart
  Widget build(BuildContext context) {
```

**Строка 266.** Создаём заглушку на тёмном фоне с иконкой отсутствующего изображения.

```dart
    const fallback = ColoredBox(color: Color(0xFF252438), child: Center(child: Icon(Icons.image_not_supported_outlined, size: 42)));
```

**Строка 267.** Если URL пуст, возвращаем заглушку без HTTP-запроса.

```dart
    if (anime.image.isEmpty) return fallback;
```

**Строка 268.** Image.network загружает постер, BoxFit.cover заполняет область, errorBuilder возвращает заглушку при ошибке.

```dart
    return Image.network(anime.image, fit: BoxFit.cover, errorBuilder: (_, __, ___) => fallback);
```

**Строка 269.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  }
```

**Строка 270.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
}
```

**Строка 272.** Повторно используемая карточка аниме без собственного State.

```dart
class AnimeCard extends StatelessWidget {
```

**Строка 273.** Модель и три флага: избранное, занятость и режим удаления из подборки.

```dart
  final Anime anime; final bool saved, busy, removeMode;
```

**Строка 274.** Три callback: детали, избранное, работа с подборкой.

```dart
  final VoidCallback onOpen, onFavorite, onCollection;
```

**Строка 275.** Начало конструктора с обязательными именованными параметрами.

```dart
  const AnimeCard({super.key, required this.anime, required this.saved, required this.busy,
```

**Строка 276.** Остальные callback и флаг обязательны; ключ передаётся родителю.

```dart
    required this.onOpen, required this.onFavorite, required this.onCollection, required this.removeMode});
```

**Строка 277.** Помечаем переопределение метода или свойства родительского класса.

```dart
  @override
```

**Строка 278.** Card обрезает содержимое по форме, не имеет внешнего отступа, содержит вертикальную колонку.

```dart
  Widget build(BuildContext context) => Card(clipBehavior: Clip.antiAlias, margin: EdgeInsets.zero, color: const Color(0xFF1C1B2A), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
```

**Строка 279.** Expanded выделяет постеру свободную высоту; InkWell обрабатывает тап для деталей, SizedBox растягивает изображение по ширине.

```dart
    Expanded(child: InkWell(onTap: onOpen, child: SizedBox(width: double.infinity, child: Poster(anime: anime)))),
```

**Строка 280.** Отступы вокруг текста и вертикальная группировка метаданных.

```dart
    Padding(padding: const EdgeInsets.fromLTRB(10, 9, 10, 0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
```

**Строка 281.** Название жирным шрифтом в одну строку, длинное обрезается многоточием.

```dart
      Text(anime.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
```

**Строка 282.** Первый жанр и год выпуска либо заглушка; остальные жанры доступны в деталях.

```dart
      Text('${anime.genres.split(' · ').first} · ${anime.year ?? "—"}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
```

**Строка 283.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    ])),
```

**Строка 284.** Строка действий начинается с отступа и оценки золотистым цветом; Expanded занимает свободную ширину.

```dart
    Row(children: [const SizedBox(width: 10), Expanded(child: Text('★ ${anime.score ?? "—"}', style: const TextStyle(color: Color(0xFFF3D17A)))),
```

**Строка 285.** Сердце меняет иконку и подсказку по saved, disabled при busy; вызывает callback изменения избранного.

```dart
      IconButton(tooltip: saved ? 'Убрать из избранного' : 'В избранное', onPressed: busy ? null : onFavorite, icon: Icon(saved ? Icons.favorite : Icons.favorite_border, color: const Color(0xFFB49AFF))),
```

**Строка 286.** Кнопка подборки меняет назначение и иконку по removeMode и отключается при записи.

```dart
      IconButton(tooltip: removeMode ? 'Убрать из подборки' : 'В подборку', onPressed: busy ? null : onCollection, icon: Icon(removeMode ? Icons.remove_circle_outline : Icons.playlist_add)),
```

**Строка 287.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
    ]),
```

**Строка 288.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
  ]));
```

**Строка 289.** Закрываем открытый список, вызов или блок по соответствующим скобкам; запятая разделяет аргументы, точка с запятой завершает инструкцию.

```dart
}
```
