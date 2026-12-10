import 'package:flutter/material.dart';

import '../../data/account_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/avatar.dart';

/// Powitanie przy pierwszym logowaniu: język, potem nick i zdjęcie.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({
    super.key,
    required this.account,
    required this.repository,
    required this.onLanguage,
    required this.onDone,
    this.pickPhoto = pickPhotoFromGallery,
  });

  final Account account;
  final AccountRepository repository;

  /// Zmienia język aplikacji od razu po wyborze.
  final ValueChanged<String> onLanguage;
  final ValueChanged<Account> onDone;
  final Future<PickedPhoto?> Function() pickPhoto;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  late final _nick = TextEditingController(text: widget.account.nickname ?? _nickFromEmail(widget.account.email));
  late String _language = widget.account.language;
  late String? _avatarUrl = widget.account.avatarUrl;
  int _step = 0;
  bool _busy = false;
  String? _error;

  static String _nickFromEmail(String? email) {
    final name = (email ?? '').split('@').first.split(RegExp(r'[._+-]')).first;
    return name.isEmpty ? '' : name[0].toUpperCase() + name.substring(1);
  }

  @override
  void dispose() {
    _nick.dispose();
    super.dispose();
  }

  Future<void> _photo(L l) async {
    final picked = await widget.pickPhoto();
    if (picked == null) return;
    if (!isAcceptablePhoto(picked)) {
      setState(() => _error = l.errPhoto);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final url = await widget.repository.uploadAvatar(picked.bytes, picked.mimeType);
      if (mounted) setState(() => _avatarUrl = url);
    } catch (_) {
      if (mounted) setState(() => _error = l.errPhoto);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _finish(L l) async {
    if (!isValidNickname(_nick.text)) {
      setState(() => _error = l.errNickname);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final saved = await widget.repository.save(nickname: _nick.text, language: _language, onboarded: true);
      widget.onDone(saved);
    } catch (_) {
      if (mounted) setState(() => _error = l.errSave);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    final children = _step == 0
        ? <Widget>[
            Text(l.onbLanguageTitle, style: t.headlineMedium),
            const SizedBox(height: AppSpacing.s),
            Text(l.onbLanguageText, style: t.bodyMedium),
            const SizedBox(height: AppSpacing.l),
            RadioGroup<String>(
              groupValue: _language,
              onChanged: (v) {
                if (v == null) return;
                setState(() => _language = v);
                widget.onLanguage(v);
              },
              child: Column(
                children: [
                  for (final e in appLanguages.entries)
                    RadioListTile<String>(key: Key('lang-${e.key}'), value: e.key, title: Text(e.value)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.l),
            FilledButton(onPressed: () => setState(() => _step = 1), child: Text(l.next)),
          ]
        : <Widget>[
            Text(l.onbProfileTitle, style: t.headlineMedium),
            const SizedBox(height: AppSpacing.s),
            Text(l.onbProfileText, style: t.bodyMedium),
            const SizedBox(height: AppSpacing.l),
            Center(
              child: Avatar(url: _avatarUrl, name: _nick.text, radius: 48),
            ),
            Center(
              child: TextButton.icon(
                onPressed: _busy ? null : () => _photo(l),
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(_avatarUrl == null ? l.addPhoto : l.changePhoto),
              ),
            ),
            const SizedBox(height: AppSpacing.m),
            TextField(
              key: const Key('onb-nick'),
              controller: _nick,
              maxLength: 40,
              decoration: InputDecoration(labelText: l.nicknameLabel),
              onChanged: (_) => setState(() {}),
            ),
            if (_error != null) Text(_error!, style: t.bodySmall?.copyWith(color: AppColors.coral)),
            const SizedBox(height: AppSpacing.m),
            FilledButton(onPressed: _busy ? null : () => _finish(l), child: Text(_busy ? l.pleaseWait : l.start)),
            TextButton(onPressed: _busy ? null : () => setState(() => _step = 0), child: Text(l.back)),
          ];
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: ListView(padding: const EdgeInsets.all(AppSpacing.l), shrinkWrap: true, children: children),
          ),
        ),
      ),
    );
  }
}
