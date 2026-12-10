import 'dart:async';

import 'package:flutter/widgets.dart';

import '../../data/location.dart';
import '../../data/locator.dart';

/// Wysyła pozycję telefonu, gdy aplikacja jest otwarta i mam choć jedną aktywną zgodę.
///
/// Bez lokalizacji w tle: po zminimalizowaniu aplikacji przestaje słuchać GPS.
/// Pozycja idzie po przejściu ok. 75 m, a gdy telefon stoi, ta sama pozycja co 5 minut,
/// żeby inni widzieli, że jest aktualna.
class LocationUploader with WidgetsBindingObserver {
  LocationUploader({required this.repository, required this.locator, this.heartbeat = const Duration(minutes: 5)});

  final LocationRepository repository;
  final Locator locator;
  final Duration heartbeat;

  StreamSubscription<GeoPoint>? _sub;
  Timer? _timer;
  Timer? _resume;
  GeoPoint? _last;
  bool _foreground = true;
  bool _started = false;
  int _sync = 0;

  bool get isRunning => _sub != null;

  void start() {
    if (_started) return;
    _started = true;
    WidgetsBinding.instance.addObserver(this);
    repository.changes.addListener(sync);
    sync();
  }

  void dispose() {
    if (!_started) return;
    _started = false;
    WidgetsBinding.instance.removeObserver(this);
    repository.changes.removeListener(sync);
    _resume?.cancel();
    _resume = null;
    _stop();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    sync();
  }

  /// Zaczyna albo przestaje słuchać GPS, zależnie od zgód i stanu aplikacji.
  Future<void> sync() async {
    final run = ++_sync;
    var want = false;
    DateTime? resumeAt;
    if (_foreground && _started) {
      try {
        final plan = await repository.uploadPlan();
        want = plan.active && await locator.check() == LocatorAccess.granted;
        resumeAt = plan.resumeAt;
      } catch (_) {
        want = false;
      }
    }
    // Nowsze wywołanie już zdecydowało.
    if (run != _sync) return;
    _resume?.cancel();
    _resume = null;
    // Po końcu pauzy zaczynamy wysyłać sami, bez czekania na ruch użytkownika.
    if (!want && resumeAt != null) {
      final wait = resumeAt.difference(DateTime.now()) + const Duration(seconds: 2);
      _resume = Timer(wait.isNegative ? Duration.zero : wait, sync);
    }
    if (want && _sub == null) {
      _sub = locator.positions().listen(_send, onError: (_) => _stop());
      _timer = Timer.periodic(heartbeat, (_) {
        final p = _last;
        if (p != null) _send(p);
      });
    } else if (!want) {
      _stop();
    }
  }

  Future<void> _send(GeoPoint p) async {
    _last = p;
    try {
      final n = await repository.report(p);
      // Zgody wygasły albo są w pauzie: przestajemy, aż coś się zmieni.
      if (n == 0) await sync();
    } catch (_) {
      // Brak sieci: następna pozycja albo heartbeat spróbują znowu.
    }
  }

  void _stop() {
    _sub?.cancel();
    _sub = null;
    _timer?.cancel();
    _timer = null;
  }
}
