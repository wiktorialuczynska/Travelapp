import 'package:flutter/material.dart';

import '../../data/auth_service.dart';
import '../../theme/app_tokens.dart';

/// Logowanie w dwóch krokach: e-mail, potem kod z wiadomości (link z wiadomości działa jako zapas).
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth});

  final AuthService auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  bool _codeSent = false;
  bool _busy = false;
  String? _error;

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action, String failMessage) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on TooManyEmails {
      if (mounted) setState(() => _error = 'Wysłaliśmy już za dużo wiadomości. Spróbuj ponownie za godzinę.');
    } catch (_) {
      if (mounted) setState(() => _error = failMessage);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  static final _codePattern = RegExp(r'^\d{6,8}$');

  Future<void> _sendCode() async {
    if (!_emailPattern.hasMatch(_email.text.trim())) {
      setState(() => _error = 'Wpisz poprawny adres e-mail.');
      return;
    }
    await _run(() async {
      await widget.auth.sendCode(_email.text);
      if (mounted) setState(() => _codeSent = true);
    }, 'Nie udało się wysłać wiadomości. Sprawdź internet i spróbuj ponownie. Nową można wysłać co minutę.');
  }

  Future<void> _verify() async {
    if (!_codePattern.hasMatch(_code.text.trim())) {
      setState(() => _error = 'Wpisz kod z wiadomości (same cyfry).');
      return;
    }
    await _run(
      () => widget.auth.verifyCode(_email.text, _code.text),
      'Kod jest nieprawidłowy albo wygasł. Wyślij nowy.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.l),
          children: [
            const SizedBox(height: AppSpacing.xl),
            Text('Podróżniczy', style: t.headlineMedium),
            const SizedBox(height: AppSpacing.s),
            Text(
              _codeSent
                  ? 'Wysłaliśmy kod na ${_email.text.trim()}. Wpisz go poniżej. Wiadomość może trafić do spamu.'
                  : 'Zaloguj się e-mailem. Wyślemy Ci kod do logowania, bez hasła.',
              style: t.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.l),
            if (!_codeSent)
              TextField(
                key: const Key('login-email'),
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: const InputDecoration(labelText: 'E-mail'),
                onSubmitted: (_) => _sendCode(),
              )
            else
              TextField(
                key: const Key('login-code'),
                controller: _code,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                maxLength: 8,
                decoration: const InputDecoration(labelText: 'Kod z e-maila'),
                onSubmitted: (_) => _verify(),
              ),
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.s),
              Text(_error!, style: t.bodySmall?.copyWith(color: AppColors.coral)),
            ],
            const SizedBox(height: AppSpacing.m),
            FilledButton(
              onPressed: _busy ? null : (_codeSent ? _verify : _sendCode),
              child: Text(_busy ? 'Chwileczkę…' : (_codeSent ? 'Zaloguj' : 'Wyślij kod')),
            ),
            if (_codeSent)
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _codeSent = false;
                        _code.clear();
                        _error = null;
                      }),
                child: const Text('Zmień e-mail'),
              ),
          ],
        ),
      ),
    );
  }
}
