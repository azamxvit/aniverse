import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'anime.dart';
import 'anime_api.dart';
import 'library_service.dart';

class HomePage extends StatefulWidget {
  final String userId; // Владелец данных текущей сессии.
  const HomePage({super.key, required this.userId});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _api = AnimeApi(); // Сетевой сервис и кэш принадлежат этому экрану.
  late final LibraryService _library;
  final _search = TextEditingController();
  late Future<List<Anime>> _catalog; // Future создаётся вне build().
  late Future<List<int>> _favorites;
  late Future<List<Map<String, dynamic>>> _collections;
  int _tab = 0, _page = 1;
  String _query = '';
  bool _busy = false, _catalogBusy = false;

  @override
  void initState() {
    super.initState();
    _library = LibraryService(Supabase.instance.client, widget.userId);
    _catalog = _watched(_api.catalog('', 1));
    _favorites = _watched(_library.favorites());
    _collections = _watched(_library.collections());
  }

  @override
  void dispose() { _search.dispose(); _api.dispose(); super.dispose(); }

  // Future может завершиться до открытия вкладки. Подписка гасит необработанную
  // ошибку, но оригинальный Future всё равно передаёт её FutureBuilder.
  Future<T> _watched<T>(Future<T> future) {
    future.then<void>((_) {}, onError: (Object e, StackTrace s) {});
    return future;
  }

  void _notice(String text) { // Общий метод показа уведомлений.
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _loadCatalog({bool newSearch = false, int? page}) async {
    if (_catalogBusy) return;
    setState(() {
      _catalogBusy = true;
      if (newSearch) { FocusScope.of(context).unfocus(); _query = _search.text.trim(); _page = 1; }
      if (page != null) _page = page;
      _catalog = _watched(_api.catalog(_query, _page));
    });
    try { await _catalog; } catch (_) { /* Ошибка отображается в FutureBuilder. */ }
    finally { if (mounted) setState(() => _catalogBusy = false); }
  }

  Future<bool> _write(Future<void> Function() operation) async {
    if (_busy || !mounted) return false;
    setState(() => _busy = true);
    try {
      await operation(); // Ждём подтверждения сервера, а не обновляем UI заранее.
      if (!mounted) return false;
      setState(() { _favorites = _watched(_library.favorites()); _collections = _watched(_library.collections()); });
      return true;
    } catch (_) {
      _notice('Не удалось сохранить изменения. Попробуйте ещё раз.');
      return false;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _askName({String initial = ''}) async {
    String name = initial; // Локальное значение, контроллер не требуется.
    return showDialog<String>(context: context, useRootNavigator: false, builder: (ctx) => AlertDialog(
      title: Text(initial.isEmpty ? 'Новая подборка' : 'Переименовать'),
      content: TextFormField(initialValue: initial, maxLength: 60, autofocus: true,
        onChanged: (value) => name = value, decoration: const InputDecoration(labelText: 'Название')),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
        FilledButton(onPressed: () { if (name.trim().isNotEmpty) Navigator.pop(ctx, name.trim()); }, child: const Text('Сохранить'))],
    ));
  }

  Future<void> _newCollection() async {
    final name = await _askName();
    if (name != null && mounted) await _write(() => _library.createCollection(name));
  }

  Future<void> _addToCollection(Anime anime) async {
    try {
      final lists = await _library.collections();
      if (!mounted) return;
      final id = await showModalBottomSheet<String>(context: context, builder: (ctx) => SafeArea(child: Column(
        mainAxisSize: MainAxisSize.min, children: [
          const Padding(padding: EdgeInsets.all(16), child: Text('Добавить в подборку')),
          if (lists.isEmpty) const Padding(padding: EdgeInsets.all(16), child: Text('Сначала создайте подборку во вкладке «Подборки».')),
          Flexible(child: ListView(shrinkWrap: true, children: [for (final row in lists) ListTile(
            leading: const Icon(Icons.folder_outlined), title: Text(row['name'] as String),
            onTap: () => Navigator.pop(ctx, row['id'] as String))])),
        ],
      )));
      if (id != null && mounted && await _write(() => _library.addItem(id, anime.id))) _notice('Добавлено в подборку');
    } catch (_) { _notice('Не удалось загрузить подборки'); }
  }

  // Полноценная страница деталей внутри стека текущего аккаунта.
  Future<void> _details(Anime anime) async {
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (ctx) => Scaffold(appBar: AppBar(title: const Text('Об аниме')),
        body: SafeArea(child: ListView(padding: const EdgeInsets.all(24), children: [
          Center(child: ClipRRect(borderRadius: BorderRadius.circular(22), child: SizedBox(height: 280, width: 195, child: Poster(anime: anime)))),
          const SizedBox(height: 20),
          Text(anime.title, style: Theme.of(ctx).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Wrap(spacing: 8, runSpacing: 8, children: [Chip(label: Text('${anime.year ?? "—"}')), Chip(label: Text('★ ${anime.score ?? "—"}')), Chip(label: Text('${anime.episodes ?? "—"} эп.'))]),
          Text(anime.genres), const SizedBox(height: 18),
          FilledButton.icon(onPressed: () { Navigator.pop(ctx); _addToCollection(anime); }, icon: const Icon(Icons.playlist_add), label: const Text('В подборку')),
          const SizedBox(height: 20), const Text('Описание', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8), Text(anime.synopsis),
        ])),
      ),
    ));
  }

  Widget _grid(List<Anime> anime, List<int> saved, {String? collectionId, VoidCallback? refresh}) {
    if (anime.isEmpty) return const Center(child: Text('Здесь пока ничего нет'));
    return GridView.builder(padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 215, mainAxisExtent: 310, crossAxisSpacing: 12, mainAxisSpacing: 12),
      itemCount: anime.length,
      itemBuilder: (context, index) {
        final a = anime[index];
        return AnimeCard(anime: a, saved: saved.contains(a.id), busy: _busy,
          onOpen: () => _details(a),
          onFavorite: () async { await _write(() => _library.setFavorite(a.id, !saved.contains(a.id))); refresh?.call(); },
          onCollection: collectionId == null ? () => _addToCollection(a) : () async {
            if (await _write(() => _library.removeItem(collectionId, a.id))) refresh?.call();
          }, removeMode: collectionId != null);
      });
  }

  Widget _catalogTab(List<int> saved) => Column(children: [
    Padding(padding: const EdgeInsets.fromLTRB(16, 8, 16, 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('ТВОЙ МИР АНИМЕ', style: TextStyle(color: Theme.of(context).colorScheme.primary, letterSpacing: 2, fontSize: 12)),
      const Text('Найди свою следующую\nисторию.', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900)),
      const SizedBox(height: 16),
      TextField(controller: _search, maxLength: 100, onSubmitted: (_) => _loadCatalog(newSearch: true),
        decoration: InputDecoration(counterText: '', hintText: 'Поиск по названию', prefixIcon: const Icon(Icons.search),
          suffixIcon: IconButton(icon: const Icon(Icons.arrow_forward), onPressed: () => _loadCatalog(newSearch: true)))),
    ])),
    Expanded(child: FutureBuilder<List<Anime>>(future: _catalog, builder: (context, s) {
      if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
      if (s.hasError) return ErrorPanel(onRetry: () => _loadCatalog());
      return _grid(s.data ?? [], saved);
    })),
    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
      IconButton(onPressed: !_catalogBusy && _page > 1 ? () => _loadCatalog(page: _page - 1) : null, icon: const Icon(Icons.chevron_left)),
      Text('Страница $_page'), IconButton(onPressed: _catalogBusy ? null : () => _loadCatalog(page: _page + 1), icon: const Icon(Icons.chevron_right)),
    ]),
  ]);

  Widget _collectionsTab(List<int> saved) => FutureBuilder<List<Map<String, dynamic>>>(future: _collections, builder: (context, s) {
    if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
    if (s.hasError) return ErrorPanel(onRetry: () => setState(() => _collections = _watched(_library.collections())));
    final rows = s.data ?? [];
    return ListView(padding: const EdgeInsets.all(16), children: [
      FilledButton.icon(onPressed: _busy ? null : _newCollection, icon: const Icon(Icons.add), label: const Text('Создать подборку')),
      const SizedBox(height: 16),
      if (rows.isEmpty) const Text('Создайте свою первую подборку'),
      for (final row in rows) Card(child: ListTile(leading: const Icon(Icons.collections_bookmark_outlined), title: Text(row['name'] as String),
        onTap: () => _openCollection(row['id'] as String, row['name'] as String),
        trailing: PopupMenuButton<String>(onSelected: (action) async {
          final id = row['id'] as String;
          if (action == 'rename') { final name = await _askName(initial: row['name'] as String); if (name != null && mounted) await _write(() => _library.renameCollection(id, name)); }
          if (action == 'delete') {
            if (!context.mounted) return;
            final yes = await showDialog<bool>(context: context, useRootNavigator: false, builder: (ctx) => AlertDialog(title: const Text('Удалить подборку?'), content: const Text('Избранное не будет удалено.'), actions: [TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Отмена')), FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Удалить'))]));
            if (yes == true && mounted) await _write(() => _library.deleteCollection(id));
          }
        }, itemBuilder: (_) => const [PopupMenuItem(value: 'rename', child: Text('Переименовать')), PopupMenuItem(value: 'delete', child: Text('Удалить'))]),
      )),
    ]);
  });

  Future<void> _openCollection(String id, String name) async {
    // Future сохраняется вне builder; после операции загружается вновь.
    var future = _watched(_library.items(id).then(_api.resolve));
    await showModalBottomSheet<void>(context: context, isScrollControlled: true, builder: (ctx) => SafeArea(
      child: FractionallySizedBox(heightFactor: .9, child: StatefulBuilder(builder: (ctx, localSetState) {
        void refresh() { if (ctx.mounted) localSetState(() => future = _watched(_library.items(id).then(_api.resolve))); }
        return Column(children: [Padding(padding: const EdgeInsets.all(16), child: Text(name, style: Theme.of(ctx).textTheme.headlineSmall)),
          Expanded(child: FutureBuilder<List<Anime>>(future: future, builder: (ctx, s) {
            if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
            if (s.hasError) return ErrorPanel(onRetry: refresh);
            return FutureBuilder<List<int>>(future: _favorites, builder: (ctx, f) {
              if (f.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
              if (f.hasError) return const Center(child: Text('Не удалось загрузить избранное'));
              return _grid(s.data ?? [], f.data ?? [], collectionId: id, refresh: refresh);
            });
          })),
        ]);
      })),
    ));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('ANIVERSE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 3)), actions: [IconButton(onPressed: _busy ? null : () async { try { await Supabase.instance.client.auth.signOut(); } catch (_) { _notice('Не удалось выйти'); } }, icon: const Icon(Icons.logout), tooltip: 'Выйти')]),
    body: SafeArea(child: FutureBuilder<List<int>>(future: _favorites, builder: (context, f) {
      if (f.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
      if (f.hasError) return ErrorPanel(onRetry: () => setState(() => _favorites = _watched(_library.favorites())));
      final saved = f.data ?? [];
      if (_tab == 0) return _catalogTab(saved);
      if (_tab == 1) return SavedGrid(key: ValueKey(saved.join(',')), api: _api, ids: saved, builder: (data) => _grid(data, saved));
      if (_tab == 2) return _collectionsTab(saved);
      return Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
        const Icon(Icons.account_circle_outlined, size: 88), const SizedBox(height: 16),
        Text(Supabase.instance.client.auth.currentUser?.email ?? '', textAlign: TextAlign.center),
        Text('В избранном: ${saved.length}'),
      ])));
    })),
    bottomNavigationBar: NavigationBar(selectedIndex: _tab, onDestinationSelected: (index) => setState(() => _tab = index), destinations: const [
      NavigationDestination(icon: Icon(Icons.explore_outlined), label: 'Каталог'),
      NavigationDestination(icon: Icon(Icons.favorite_border), label: 'Избранное'),
      NavigationDestination(icon: Icon(Icons.collections_bookmark_outlined), label: 'Подборки'),
      NavigationDestination(icon: Icon(Icons.person_outline), label: 'Профиль'),
    ]),
  );
}

// Отдельный StatefulWidget не пересоздаёт сетевой Future при каждом build().
class SavedGrid extends StatefulWidget {
  final AnimeApi api; final List<int> ids; final Widget Function(List<Anime>) builder;
  const SavedGrid({super.key, required this.api, required this.ids, required this.builder});
  @override
  State<SavedGrid> createState() => _SavedGridState();
}
class _SavedGridState extends State<SavedGrid> {
  late Future<List<Anime>> _data;
  @override
  void initState() { super.initState(); _data = widget.api.resolve(widget.ids); }
  @override
  Widget build(BuildContext context) => FutureBuilder<List<Anime>>(future: _data, builder: (context, s) {
    if (s.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
    if (s.hasError) return ErrorPanel(onRetry: () => setState(() => _data = widget.api.resolve(widget.ids)));
    return widget.builder(s.data ?? []);
  });
}

class ErrorPanel extends StatelessWidget {
  final VoidCallback onRetry;
  const ErrorPanel({super.key, required this.onRetry});
  @override
  Widget build(BuildContext context) => Center(child: Column(mainAxisSize: MainAxisSize.min, children: [
    const Icon(Icons.cloud_off, size: 44), const Text('Не удалось загрузить данные'), TextButton(onPressed: onRetry, child: const Text('Повторить')),
  ]));
}

class Poster extends StatelessWidget {
  final Anime anime;
  const Poster({super.key, required this.anime});
  @override
  Widget build(BuildContext context) {
    const fallback = ColoredBox(color: Color(0xFF252438), child: Center(child: Icon(Icons.image_not_supported_outlined, size: 42)));
    if (anime.image.isEmpty) return fallback;
    return Image.network(anime.image, fit: BoxFit.cover, errorBuilder: (_, _, _) => fallback);
  }
}

class AnimeCard extends StatelessWidget {
  final Anime anime; final bool saved, busy, removeMode;
  final VoidCallback onOpen, onFavorite, onCollection;
  const AnimeCard({super.key, required this.anime, required this.saved, required this.busy,
    required this.onOpen, required this.onFavorite, required this.onCollection, required this.removeMode});
  @override
  Widget build(BuildContext context) => Card(clipBehavior: Clip.antiAlias, margin: EdgeInsets.zero, color: const Color(0xFF1C1B2A), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Expanded(child: InkWell(onTap: onOpen, child: SizedBox(width: double.infinity, child: Poster(anime: anime)))),
    Padding(padding: const EdgeInsets.fromLTRB(10, 9, 10, 0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(anime.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
      Text('${anime.genres.split(' · ').first} · ${anime.year ?? "—"}', maxLines: 1, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.bodySmall),
    ])),
    Row(children: [const SizedBox(width: 10), Expanded(child: Text('★ ${anime.score ?? "—"}', style: const TextStyle(color: Color(0xFFF3D17A)))),
      IconButton(tooltip: saved ? 'Убрать из избранного' : 'В избранное', onPressed: busy ? null : onFavorite, icon: Icon(saved ? Icons.favorite : Icons.favorite_border, color: const Color(0xFFB49AFF))),
      IconButton(tooltip: removeMode ? 'Убрать из подборки' : 'В подборку', onPressed: busy ? null : onCollection, icon: Icon(removeMode ? Icons.remove_circle_outline : Icons.playlist_add)),
    ]),
  ]));
}
