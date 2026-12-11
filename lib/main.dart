import 'package:material_ui/material_ui.dart'; // Material 3 и основные виджеты.
import 'package:supabase_flutter/supabase_flutter.dart'; // Auth и Data API.
import 'auth_page.dart'; // Экран входа и регистрации.
import 'home_page.dart'; // Закрытая часть приложения.

Future<void> main() async { // Сначала конфигурация, затем UI.
  WidgetsFlutterBinding.ensureInitialized(); // Инициализация платформенных плагинов.
  const url = String.fromEnvironment('SUPABASE_URL'); // Публичный URL из --dart-define.
  const key = String.fromEnvironment('SUPABASE_KEY'); // Только publishable key.
  if (!url.startsWith('https://') || !key.startsWith('sb_publishable_')) {
    runApp(const MaterialApp(home: Scaffold(body: Center(child: Text('Укажите HTTPS URL и publishable key')))));
    return; // Не запускаем приложение с некорректной конфигурацией.
  }
  await Supabase.initialize(url: url, publishableKey: key, debug: false,
    authOptions: const FlutterAuthClientOptions(localStorage: EmptyLocalStorage(), detectSessionInUri: false),
  ); // Токены сессии только в памяти: после завершения процесса нужен новый вход.
  runApp(const Aniverse()); // Запуск приложения.
}

class Aniverse extends StatelessWidget {
  const Aniverse({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ANIVERSE', debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true, brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB49AFF), brightness: Brightness.dark),
        scaffoldBackgroundColor: const Color(0xFF101019),
        inputDecorationTheme: InputDecorationTheme(filled: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(18), borderSide: BorderSide.none)),
      ),
      home: const AuthGate(), // Вход либо закрытая часть по состоянию сессии.
    );
  }
}

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = Supabase.instance.client.auth;
    return StreamBuilder<AuthState>( // Слушаем вход, выход, обновление токена.
      stream: auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = auth.currentSession; // SDK хранит активную сессию.
        if (session == null) return const AuthPage();
        // Ключ заставляет Flutter удалить старое состояние при смене пользователя.
        return Navigator(
          key: ValueKey(session.user.id), // Отдельный стек маршрутов для аккаунта.
          onGenerateRoute: (_) => MaterialPageRoute<void>(
            builder: (_) => HomePage(userId: session.user.id),
          ),
        );
      },
    );
  }
}
