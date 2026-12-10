import 'package:flutter/material.dart';

import '../../config/links.dart';

import '../../data/auth_service.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/google_logo.dart';

enum _Mode { code, password }

enum _Step { form, enterCode, resetPassword }

/// Logowanie: kod z e-maila (bez hasła) albo e-mail i hasło, z zakładaniem konta i resetem hasła.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.auth});

  final AuthService auth;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  _Mode _mode = _Mode.code;
  _Step _step = _Step.form;
  CodePurpose _purpose = CodePurpose.login;
  bool _busy = false;
  String? _error;

  /// Logowania Apple/Google włączone w Supabase (puste, dopóki nie są skonfigurowane).
  Set<SocialProvider> _social = {};

  @override
  void initState() {
    super.initState();
    widget.auth.socialProviders().then((p) {
      if (mounted) setState(() => _social = p);
    });
  }

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _codePattern = RegExp(r'^\d{6,8}$');

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  String _message(L l, Object error) {
    if (error is! AuthFailure) return l.errGeneric;
    return switch (error.problem) {
      AuthProblem.tooManyEmails => l.errTooManyEmails,
      AuthProblem.wrongPassword => l.errWrongPassword,
      AuthProblem.emailNotConfirmed => l.errEmailNotConfirmed,
      AuthProblem.accountExists => l.errAccountExists,
      AuthProblem.weakPassword => l.errWeakPassword,
      AuthProblem.badCode => l.errCode,
      AuthProblem.other => l.errGeneric,
    };
  }

  /// Uruchamia akcję z blokadą przycisków; [fallback] to komunikat dla nieznanych błędów.
  Future<void> _run(Future<void> Function() action, String fallback) async {
    final l = L.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on AuthFailure catch (e) {
      if (mounted) setState(() => _error = e.problem == AuthProblem.other ? fallback : _message(l, e));
    } catch (_) {
      if (mounted) setState(() => _error = fallback);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  bool _checkEmail(L l) {
    if (_emailPattern.hasMatch(_email.text.trim())) return true;
    setState(() => _error = l.errEmail);
    return false;
  }

  bool _checkPassword(L l) {
    if (_password.text.length >= 8) return true;
    setState(() => _error = l.errPasswordShort);
    return false;
  }

  bool _checkCode(L l) {
    if (_codePattern.hasMatch(_code.text.trim())) return true;
    setState(() => _error = l.errCodeFormat);
    return false;
  }

  Future<void> _sendCode(L l) async {
    if (!_checkEmail(l)) return;
    await _run(() async {
      await widget.auth.sendCode(_email.text);
      if (mounted) _askForCode(CodePurpose.login);
    }, l.errSend);
  }

  Future<void> _verify(L l) async {
    if (!_checkCode(l)) return;
    await _run(() => widget.auth.verifyCode(_email.text, _code.text, purpose: _purpose), l.errCode);
  }

  Future<void> _signIn(L l) async {
    if (!_checkEmail(l) || !_checkPassword(l)) return;
    await _run(() => widget.auth.signInWithPassword(_email.text, _password.text), l.errGeneric);
  }

  Future<void> _signUp(L l) async {
    if (!_checkEmail(l) || !_checkPassword(l)) return;
    await _run(() async {
      final needsCode = await widget.auth.signUp(_email.text, _password.text);
      if (needsCode && mounted) _askForCode(CodePurpose.signup);
    }, l.errGeneric);
  }

  Future<void> _forgot(L l) async {
    if (!_checkEmail(l)) return;
    await _run(() async {
      await widget.auth.sendPasswordReset(_email.text);
      if (mounted) {
        setState(() {
          _step = _Step.resetPassword;
          _password.clear();
        });
      }
    }, l.errSend);
  }

  Future<void> _reset(L l) async {
    if (!_checkCode(l) || !_checkPassword(l)) return;
    await _run(() => widget.auth.resetPassword(_email.text, _code.text, _password.text), l.errCode);
  }

  Future<void> _signInWith(L l, SocialProvider p) => _run(() => widget.auth.signInWith(p), l.errSocial);

  List<Widget> _socialButtons(L l, TextTheme t) => [
    const SizedBox(height: AppSpacing.l),
    Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.s),
          child: Text(l.loginOr, style: t.bodySmall),
        ),
        const Expanded(child: Divider()),
      ],
    ),
    const SizedBox(height: AppSpacing.m),
    if (_social.contains(SocialProvider.apple)) ...[
      // Wygląd zgodny z zasadami Apple: czarny przycisk z logo.
      FilledButton.icon(
        key: const Key('login-apple'),
        style: FilledButton.styleFrom(backgroundColor: Colors.black, foregroundColor: Colors.white),
        onPressed: _busy ? null : () => _signInWith(l, SocialProvider.apple),
        icon: const Icon(Icons.apple),
        label: Text(l.continueApple),
      ),
      const SizedBox(height: AppSpacing.s),
    ],
    if (_social.contains(SocialProvider.google))
      // Wygląd zgodny z zasadami Google: jasny przycisk z kolorowym logo „G”.
      OutlinedButton.icon(
        key: const Key('login-google'),
        style: OutlinedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: const Color(0xFF1F1F1F)),
        onPressed: _busy ? null : () => _signInWith(l, SocialProvider.google),
        icon: const GoogleLogo(),
        label: Text(l.continueGoogle),
      ),
  ];

  void _askForCode(CodePurpose purpose) => setState(() {
    _step = _Step.enterCode;
    _purpose = purpose;
  });

  void _back() => setState(() {
    _step = _Step.form;
    _code.clear();
    _error = null;
  });

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    final email = _email.text.trim();

    final String intro;
    final List<Widget> fields;
    final List<Widget> actions;
    switch (_step) {
      case _Step.form:
        intro = _mode == _Mode.code ? l.loginIntroCode : l.loginIntroPassword;
        fields = [
          TextField(
            key: const Key('login-email'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            autofillHints: const [AutofillHints.email],
            decoration: InputDecoration(labelText: l.emailLabel),
            onSubmitted: (_) => _mode == _Mode.code ? _sendCode(l) : null,
          ),
          if (_mode == _Mode.password) ...[
            const SizedBox(height: AppSpacing.m),
            TextField(
              key: const Key('login-password'),
              controller: _password,
              obscureText: true,
              autofillHints: const [AutofillHints.password],
              decoration: InputDecoration(labelText: l.passwordLabel),
              onSubmitted: (_) => _signIn(l),
            ),
          ],
        ];
        actions = _mode == _Mode.code
            ? [
                FilledButton(
                  onPressed: _busy ? null : () => _sendCode(l),
                  child: Text(_busy ? l.pleaseWait : l.sendCode),
                ),
              ]
            : [
                FilledButton(onPressed: _busy ? null : () => _signIn(l), child: Text(_busy ? l.pleaseWait : l.signIn)),
                const SizedBox(height: AppSpacing.s),
                OutlinedButton(onPressed: _busy ? null : () => _signUp(l), child: Text(l.createAccount)),
                TextButton(onPressed: _busy ? null : () => _forgot(l), child: Text(l.forgotPassword)),
              ];
      case _Step.enterCode:
        intro = _purpose == CodePurpose.signup ? l.confirmSignupTo(email) : l.codeSentTo(email);
        fields = [_codeField(l, () => _verify(l))];
        actions = [
          FilledButton(onPressed: _busy ? null : () => _verify(l), child: Text(_busy ? l.pleaseWait : l.signIn)),
          TextButton(onPressed: _busy ? null : _back, child: Text(l.changeEmail)),
        ];
      case _Step.resetPassword:
        intro = l.resetSentTo(email);
        fields = [
          _codeField(l, null),
          const SizedBox(height: AppSpacing.m),
          TextField(
            key: const Key('login-new-password'),
            controller: _password,
            obscureText: true,
            autofillHints: const [AutofillHints.newPassword],
            decoration: InputDecoration(labelText: l.newPasswordLabel),
            onSubmitted: (_) => _reset(l),
          ),
        ];
        actions = [
          FilledButton(onPressed: _busy ? null : () => _reset(l), child: Text(_busy ? l.pleaseWait : l.setNewPassword)),
          TextButton(onPressed: _busy ? null : _back, child: Text(l.back)),
        ];
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(
              padding: const EdgeInsets.all(AppSpacing.l),
              shrinkWrap: true,
              children: [
                Text(l.appName, style: t.headlineMedium),
                const SizedBox(height: AppSpacing.m),
                if (_step == _Step.form) ...[
                  SegmentedButton<_Mode>(
                    segments: [
                      ButtonSegment(value: _Mode.code, label: Text(l.loginWithCode)),
                      ButtonSegment(value: _Mode.password, label: Text(l.loginWithPassword)),
                    ],
                    selected: {_mode},
                    showSelectedIcon: false,
                    onSelectionChanged: _busy
                        ? null
                        : (s) => setState(() {
                            _mode = s.first;
                            _error = null;
                          }),
                  ),
                  const SizedBox(height: AppSpacing.m),
                ],
                Text(intro, style: t.bodyMedium),
                const SizedBox(height: AppSpacing.l),
                ...fields,
                if (_error != null) ...[
                  const SizedBox(height: AppSpacing.s),
                  Text(_error!, style: t.bodySmall?.copyWith(color: Theme.of(context).colorScheme.error)),
                ],
                const SizedBox(height: AppSpacing.m),
                ...actions,
                if (_step == _Step.form && _social.isNotEmpty) ..._socialButtons(l, t),
                const SizedBox(height: AppSpacing.l),
                Center(
                  child: TextButton(
                    onPressed: () => openPrivacyPolicy(Localizations.localeOf(context).languageCode),
                    child: Text(l.privacyPolicy, style: t.bodySmall),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _codeField(L l, VoidCallback? onSubmit) => TextField(
    key: const Key('login-code'),
    controller: _code,
    keyboardType: TextInputType.number,
    autofillHints: const [AutofillHints.oneTimeCode],
    maxLength: 8,
    decoration: InputDecoration(labelText: l.codeLabel),
    onSubmitted: onSubmit == null ? null : (_) => onSubmit(),
  );
}
