import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthPage extends StatefulWidget {
  const AuthPage({super.key});
  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>(); // Доступ к проверке всех полей формы.
  final _email = TextEditingController(); // Ввод email.
  final _password = TextEditingController(); // Ввод пароля.
  bool _register = false, _busy = false, _hidden = true; // Режим, загрузка, видимость.
  String? _message; // Сообщение пользователю, без технических подробностей.

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return; // Запрещаем повтор и неверный ввод.
    setState(() { _busy = true; _message = null; });
    final auth = Supabase.instance.client.auth;
    try {
      if (_register) {
        final result = await auth.signUp(email: _email.text.trim(), password: _password.text);
        if (!mounted) return; // Экран мог закрыться во время запроса.
        if (result.session == null) { // Email confirmation включён на сервере.
          _password.clear(); // Не держим пароль в поле после регистрации.
          setState(() { _register = false; _message = 'Если письмо отправлено, подтвердите email в браузере и войдите.'; });
        }
      } else {
        await auth.signInWithPassword(email: _email.text.trim(), password: _password.text);
        // AuthGate откроет каталог после события успешного входа.
      }
    } catch (_) {
      if (mounted) setState(() { _message = 'Не удалось выполнить запрос. Проверьте данные, подтверждение email и сеть.'; });
    } finally {
      if (mounted) setState(() { _busy = false; });
    }
  }

  @override
  void dispose() { _email.dispose(); _password.dispose(); super.dispose(); } // Освобождаем контроллеры.

  @override
  Widget build(BuildContext context) {
    return Scaffold(body: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(28),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440),
        child: Form(key: _form, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Icon(Icons.auto_awesome, size: 64, color: Color(0xFFB49AFF)),
          const SizedBox(height: 18),
          const Text('ANIVERSE', textAlign: TextAlign.center, style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900, letterSpacing: 4)),
          const SizedBox(height: 8),
          Text(_register ? 'Создайте свою аниме-вселенную' : 'Ваши любимые истории ждут', textAlign: TextAlign.center),
          const SizedBox(height: 32),
          TextFormField(controller: _email, enabled: !_busy, keyboardType: TextInputType.emailAddress,
            autocorrect: false, decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline)),
            validator: (value) => RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value?.trim() ?? '') ? null : 'Введите корректный email'),
          const SizedBox(height: 14),
          TextFormField(controller: _password, enabled: !_busy, obscureText: _hidden,
            autocorrect: false, enableSuggestions: false,
            decoration: InputDecoration(labelText: 'Пароль', prefixIcon: const Icon(Icons.lock_outline),
              suffixIcon: IconButton(onPressed: () => setState(() => _hidden = !_hidden), icon: Icon(_hidden ? Icons.visibility_off : Icons.visibility))),
            validator: (value) => (value ?? '').length < (_register ? 12 : 1) ? 'Введите пароль${_register ? " (от 12 символов)" : ""}' : null),
          const SizedBox(height: 24),
          if (_message != null) Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(_message!)),
          FilledButton(onPressed: _busy ? null : _submit, child: Padding(padding: const EdgeInsets.all(14),
            child: _busy ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2)) : Text(_register ? 'Создать аккаунт' : 'Войти'))),
          TextButton(onPressed: _busy ? null : () { setState(() { _register = !_register; _message = null; _hidden = true; }); _password.clear(); },
            child: Text(_register ? 'Уже есть аккаунт? Войти' : 'Нет аккаунта? Зарегистрироваться')),
        ])),
      ),
    ))));
  }
}
