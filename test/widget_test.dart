import 'package:aniverse/auth_page.dart';
import 'package:aniverse/home_page.dart';
import 'package:aniverse/main.dart' as app;
import 'package:aniverse/anime.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Missing backend configuration shows setup guidance', (tester) async {
    await app.main();
    await tester.pump();
    expect(find.text('Укажите HTTPS URL и publishable key'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Login validates email and empty password before network access', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthPage()));
    await tester.enterText(find.byType(TextFormField).first, 'invalid');
    await tester.tap(find.text('Войти'));
    await tester.pumpAndSettle();
    expect(find.text('Введите корректный email'), findsOneWidget);
    expect(find.text('Введите пароль'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Registration requires twelve characters and clears password on mode change', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AuthPage()));
    await tester.tap(find.text('Нет аккаунта? Зарегистрироваться'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'test@example.com');
    await tester.enterText(find.byType(TextFormField).last, 'short');
    await tester.tap(find.text('Создать аккаунт'));
    await tester.pumpAndSettle();
    expect(find.text('Введите пароль (от 12 символов)'), findsOneWidget);
    await tester.tap(find.text('Уже есть аккаунт? Войти'));
    await tester.pumpAndSettle();
    final password = tester.widget<TextFormField>(find.byType(TextFormField).last);
    expect(password.controller!.text, isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Missing poster renders a fallback without a network request', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Poster(
      anime: Anime(id: 1, title: 'Title', image: '', synopsis: '', genres: ''),
    ))));
    expect(find.byIcon(Icons.image_not_supported_outlined), findsOneWidget);
    expect(find.byType(Image), findsNothing);
  });
}
