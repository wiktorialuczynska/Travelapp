import 'package:flutter/material.dart';

import '../../data/account_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/avatar.dart';

/// Konto na ekranie profilu: zdjęcie, nick, język i hasło.
class AccountSection extends StatefulWidget {
  const AccountSection({
    super.key,
    required this.repository,
    required this.onLanguage,
    this.pickPhoto = pickPhotoFromGallery,
  });

  final AccountRepository repository;
  final ValueChanged<String> onLanguage;
  final Future<PickedPhoto?> Function() pickPhoto;

  @override
  State<AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends State<AccountSection> {
  final _nick = TextEditingController();
  Account? _account;
  bool _busy = false;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _nick.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final a = await widget.repository.load();
      if (!mounted) return;
      setState(() {
        _account = a;
        _nick.text = a.nickname ?? '';
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _toast(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _guard(Future<void> Function() action, String error) async {
    setState(() => _busy = true);
    try {
      await action();
    } catch (_) {
      if (mounted) _toast(error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _photo(L l) async {
    final picked = await widget.pickPhoto();
    if (picked == null) return;
    if (!isAcceptablePhoto(picked)) return _toast(l.errPhoto);
    await _guard(() async {
      final url = await widget.repository.uploadAvatar(picked.bytes, picked.mimeType);
      if (mounted) setState(() => _account = _account!.copyWith(avatarUrl: url));
    }, l.errPhoto);
  }

  Future<void> _saveNick(L l) async {
    if (!isValidNickname(_nick.text)) return _toast(l.errNickname);
    await _guard(() async {
      final a = await widget.repository.save(nickname: _nick.text);
      if (!mounted) return;
      setState(() => _account = a);
      _toast(l.accountSaved);
    }, l.errSave);
  }

  Future<void> _language(L l, String code) async {
    widget.onLanguage(code);
    await _guard(() async {
      final a = await widget.repository.save(language: code);
      if (mounted) setState(() => _account = a);
    }, l.errSave);
  }

  Future<void> _password(L l) async {
    final password = await showDialog<String>(context: context, builder: (_) => const _PasswordDialog());
    if (password == null) return;
    await _guard(() async {
      await widget.repository.setPassword(password);
      if (mounted) _toast(l.passwordSaved);
    }, l.errSave);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    final a = _account;
    if (a == null) {
      return _failed
          ? TextButton(onPressed: _load, child: Text(l.retry))
          : const Padding(padding: EdgeInsets.all(AppSpacing.m), child: LinearProgressIndicator());
    }
    final nickChanged = _nick.text.trim() != (a.nickname ?? '');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.accountSection, style: t.titleSmall),
        const SizedBox(height: AppSpacing.s),
        Row(
          children: [
            InkWell(
              customBorder: const CircleBorder(),
              onTap: _busy ? null : () => _photo(l),
              child: Avatar(url: a.avatarUrl, name: a.nickname, radius: 32),
            ),
            const SizedBox(width: AppSpacing.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(a.nickname ?? '', style: t.titleMedium),
                  if (a.email != null) Text(a.email!, style: t.bodySmall),
                  TextButton(
                    onPressed: _busy ? null : () => _photo(l),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero),
                    child: Text(a.avatarUrl == null ? l.addPhoto : l.changePhoto),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s),
        TextField(
          key: const Key('account-nick'),
          controller: _nick,
          maxLength: 40,
          decoration: InputDecoration(
            labelText: l.nicknameLabel,
            suffixIcon: nickChanged
                ? IconButton(
                    tooltip: l.save,
                    icon: const Icon(Icons.check),
                    onPressed: _busy ? null : () => _saveNick(l),
                  )
                : null,
          ),
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _saveNick(l),
        ),
        DropdownButtonFormField<String>(
          key: const Key('account-language'),
          initialValue: a.language,
          decoration: InputDecoration(labelText: l.languageLabel),
          items: [for (final e in appLanguages.entries) DropdownMenuItem(value: e.key, child: Text(e.value))],
          onChanged: _busy ? null : (v) => v == null || v == a.language ? null : _language(l, v),
        ),
        const SizedBox(height: AppSpacing.s),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: _busy ? null : () => _password(l),
            icon: const Icon(Icons.lock_outline),
            label: Text(l.setPassword),
          ),
        ),
      ],
    );
  }
}

class _PasswordDialog extends StatefulWidget {
  const _PasswordDialog();

  @override
  State<_PasswordDialog> createState() => _PasswordDialogState();
}

class _PasswordDialogState extends State<_PasswordDialog> {
  final _c = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _ok(L l) {
    if (_c.text.length < 8) return setState(() => _error = l.errPasswordShort);
    Navigator.pop(context, _c.text);
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return AlertDialog(
      title: Text(l.setPassword),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.setPasswordText),
          const SizedBox(height: AppSpacing.m),
          TextField(
            key: const Key('set-password'),
            controller: _c,
            obscureText: true,
            autofocus: true,
            autofillHints: const [AutofillHints.newPassword],
            decoration: InputDecoration(labelText: l.newPasswordLabel, errorText: _error),
            onSubmitted: (_) => _ok(l),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.cancel)),
        FilledButton(onPressed: () => _ok(l), child: Text(l.save)),
      ],
    );
  }
}
