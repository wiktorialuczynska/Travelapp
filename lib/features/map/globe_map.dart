import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../data/countries.dart';
import '../../data/country_visits_repository.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_tokens.dart';
import 'globe.dart';

/// Globus albo płaska mapa (przełączane z animacją).
enum MapMode { globe, flat }

/// Wygląd mapy: zwykły albo „zdrapka” (złota folia, odwiedzone kraje odsłonięte w kolorach).
enum MapLook { classic, scratch }

/// Interaktywna mapa świata: przeciąganie z rozpędem, płynne przybliżanie, stuknięcie kraju.
class GlobeMap extends StatefulWidget {
  const GlobeMap({
    super.key,
    required this.countries,
    required this.visits,
    required this.onCountryTap,
    this.mode = MapMode.globe,
    this.look = MapLook.classic,
    this.autoRotate = true,
  });

  final List<Country> countries;
  final Map<String, VisitStatus> visits;
  final ValueChanged<Country> onCountryTap;
  final MapMode mode;
  final MapLook look;

  /// Powolny obrót globusa, gdy nikt go nie dotyka (przez kilkanaście sekund).
  final bool autoRotate;

  @override
  State<GlobeMap> createState() => GlobeMapState();
}

/// Stan widoku, który zmienia się w każdej klatce; malarz słucha jego zmian.
class _View extends ChangeNotifier {
  double t = 0, lon0 = -15, tilt = -35, zoom = 1, zoomTo = 1, panY = 0;
  double vx = 0, vy = 0;
  Size size = Size.zero;
  final flashes = <String, Duration>{};
  Duration now = Duration.zero;

  void changed() => notifyListeners();
}

class GlobeMapState extends State<GlobeMap> with SingleTickerProviderStateMixin {
  final _view = _View();
  late final Ticker _ticker = createTicker(_tick);
  late _Geometry _geometry = _Geometry(widget.countries);
  ui.Image? _grain;

  // Animacja przejścia globus ↔ mapa: postęp 0..1 liczony z czasu kolejnych klatek.
  double? _animFrom, _animTo;
  double _animProgress = 0;
  static const _morphDuration = Duration(milliseconds: 1100);

  Duration? _last;
  Duration _lastInput = Duration.zero;
  final _pointers = <int, Offset>{};
  Offset? _tapStart;
  Duration? _tapStartTime;
  bool _multiTouch = false;
  double? _pinch;
  Duration? _lastMove;
  double? _panZoomStart;

  /// Postęp przejścia: 0 globus, 1 płaska mapa.
  @visibleForTesting
  double get morph => _view.t;

  bool get _reduceMotion => MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  @override
  void initState() {
    super.initState();
    if (widget.mode == MapMode.flat) _setFlatView(1, immediate: true);
    if (widget.look == MapLook.scratch) _makeGrain();
    _wake();
  }

  @override
  void didUpdateWidget(GlobeMap oldWidget) {
    final old = oldWidget;
    super.didUpdateWidget(old);
    if (!identical(old.countries, widget.countries)) _geometry = _Geometry(widget.countries);
    if (old.mode != widget.mode) _morphTo(widget.mode == MapMode.flat ? 1 : 0);
    if (widget.look == MapLook.scratch) _makeGrain();
    for (final e in widget.visits.entries) {
      if (e.value == VisitStatus.visited && old.visits[e.key] != VisitStatus.visited) {
        _view.flashes[e.key] = _view.now;
      }
    }
    _wake();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _view.dispose();
    _grain?.dispose();
    super.dispose();
  }

  void _setFlatView(double t, {bool immediate = false}) {
    _view.zoomTo = t > 0.5 ? 1.35 : 1;
    _view.panY = t > 0.5 ? _view.size.height * 0.08 : 0;
    if (immediate) {
      _view.t = t;
      _view.zoom = _view.zoomTo;
    }
  }

  void _morphTo(double target) {
    _setFlatView(target);
    if (_reduceMotion) {
      _view.t = target;
      _view.zoom = _view.zoomTo;
      _view.changed();
      return;
    }
    _animFrom = _view.t;
    _animTo = target;
    _animProgress = 0;
  }

  void _makeGrain() {
    if (_grain != null) return;
    // Drobne ziarno złotej folii: losowe jasne i ciemne piksele na przezroczystym tle.
    const n = 96;
    final rnd = math.Random(7);
    final px = Uint8List(n * n * 4);
    for (var i = 0; i < 900; i++) {
      final at = (rnd.nextInt(n) * n + rnd.nextInt(n)) * 4;
      final light = rnd.nextBool();
      px[at] = light ? 255 : 110;
      px[at + 1] = light ? 255 : 70;
      px[at + 2] = light ? 255 : 0;
      px[at + 3] = (rnd.nextDouble() * 30).round();
    }
    ui.decodeImageFromPixels(px, n, n, ui.PixelFormat.rgba8888, (img) {
      if (!mounted) return img.dispose();
      setState(() => _grain = img);
    });
  }

  /// Uruchamia odświeżanie klatek, jeśli coś się rusza.
  void _wake() {
    if (!_ticker.isActive) {
      _last = null;
      _ticker.start();
    }
    _view.changed();
  }

  void _tick(Duration elapsed) {
    // Czas liczymy sami (zegar tickera zaczyna od zera po każdym wznowieniu).
    final last = _last;
    final dt = last == null ? 1 / 60 : (elapsed - last).inMicroseconds / 1e6;
    _last = elapsed;
    final now = _view.now + Duration(microseconds: (dt * 1e6).round());
    _view.now = now;
    var moving = false;

    if (_animTo != null) {
      _animProgress = (_animProgress + dt / (_morphDuration.inMicroseconds / 1e6)).clamp(0.0, 1.0);
      final p = _animProgress;
      _view.t = _animFrom! + (_animTo! - _animFrom!) * p;
      if (p >= 1) _animTo = null;
      moving = true;
    }
    if (_pointers.isEmpty && (_view.vx.abs() > 4 || _view.vy.abs() > 4)) {
      _drag(_view.vx * dt, _view.vy * dt);
      final decay = math.exp(-4.2 * dt);
      _view.vx *= decay;
      _view.vy *= decay;
      moving = true;
    } else if (_pointers.isEmpty) {
      _view.vx = _view.vy = 0;
    }
    if ((_view.zoomTo - _view.zoom).abs() > 0.001) {
      _view.zoom += (_view.zoomTo - _view.zoom) * (1 - math.exp(-dt / 0.07));
      _clampPan();
      moving = true;
    }
    if (_view.flashes.isNotEmpty) {
      _view.flashes.removeWhere((_, start) => now - start > const Duration(milliseconds: 700));
      moving = true;
    }
    final idle = now - _lastInput;
    final spinning =
        widget.autoRotate &&
        !_reduceMotion &&
        _view.t < 0.5 &&
        _pointers.isEmpty &&
        idle > const Duration(milliseconds: 2500) &&
        idle < const Duration(seconds: 20);
    if (spinning) {
      _view.lon0 += 7 * dt;
      moving = true;
    }
    if (moving) _view.changed();
    final waitingToSpin = widget.autoRotate && !_reduceMotion && _view.t < 0.5 && idle < const Duration(seconds: 20);
    if (!moving && !waitingToSpin && _pointers.isEmpty) _ticker.stop();
  }

  double get _scale {
    final s = _view.size;
    final e = easeInOutCubic(_view.t);
    final r = math.min(s.width, s.height) * GlobeProjection.globeRadiusFactor;
    final f = s.width / GlobeProjection.flatWidthDivisor;
    return (r + (f - r) * e) * _view.zoom;
  }

  void _drag(double dx, double dy) {
    final deg = 180 / (_scale * math.pi);
    _view.lon0 += dx * deg;
    if (_view.t < 0.5) {
      _view.tilt = (_view.tilt - dy * deg).clamp(-75.0, 75.0);
    } else {
      _view.panY += dy;
      _clampPan();
    }
  }

  void _clampPan() {
    final maxPan = math.max(0.0, (_view.zoom - 1) * _view.size.height * 0.5);
    _view.panY = _view.panY.clamp(-maxPan, maxPan);
  }

  /// Przybliżenie (>1) albo oddalenie (<1), np. z przycisków albo kółka myszy.
  void zoomBy(double factor) {
    _view.zoomTo = (_view.zoomTo * factor).clamp(1.0, 8.0);
    _input();
  }

  void _input() {
    _lastInput = _view.now;
    _wake();
  }

  void _down(PointerDownEvent e) {
    _pointers[e.pointer] = e.localPosition;
    _view.vx = _view.vy = 0;
    if (_pointers.length == 1) {
      _tapStart = e.localPosition;
      _tapStartTime = e.timeStamp;
      _multiTouch = false;
    } else {
      _multiTouch = true;
      final p = _pointers.values.toList();
      _pinch = (p[0] - p[1]).distance;
    }
    _input();
  }

  void _move(PointerMoveEvent e) {
    final before = _pointers[e.pointer];
    if (before == null) return;
    _pointers[e.pointer] = e.localPosition;
    if (_pointers.length >= 2) {
      final p = _pointers.values.toList();
      final d = (p[0] - p[1]).distance;
      if (_pinch != null && _pinch! > 0) {
        _view.zoomTo = (_view.zoomTo * d / _pinch!).clamp(1.0, 8.0);
      }
      _pinch = d;
      _input();
      return;
    }
    if (_animTo != null) return;
    final delta = e.localPosition - before;
    _drag(delta.dx, delta.dy);
    final dt = _lastMove == null ? 0.016 : math.max(0.004, (e.timeStamp - _lastMove!).inMicroseconds / 1e6);
    _view.vx = delta.dx / dt;
    _view.vy = delta.dy / dt;
    _lastMove = e.timeStamp;
    _input();
  }

  void _up(PointerEvent e, {bool cancelled = false}) {
    if (_pointers.remove(e.pointer) == null) return;
    _pinch = null;
    final start = _tapStart, startTime = _tapStartTime;
    if (!cancelled &&
        !_multiTouch &&
        _pointers.isEmpty &&
        start != null &&
        startTime != null &&
        (e.localPosition - start).distance < 8 &&
        e.timeStamp - startTime < const Duration(milliseconds: 400)) {
      _view.vx = _view.vy = 0;
      _tap(e.localPosition);
    }
    // Puszczenie po chwili bez ruchu: bez rozpędu.
    if (_lastMove != null && e.timeStamp - _lastMove! > const Duration(milliseconds: 80)) {
      _view.vx = _view.vy = 0;
    }
    if (_pointers.isEmpty) {
      _tapStart = null;
      _lastMove = null;
    }
    _input();
  }

  void _tap(Offset p) {
    if (_animTo != null) return;
    final ll = _projection().invert(p);
    if (ll == null) return;
    final c = countryAt(widget.countries, ll.$1, ll.$2);
    if (c != null) widget.onCountryTap(c);
  }

  GlobeProjection _projection() => GlobeProjection(
    size: _view.size,
    t: _view.t,
    lon0: _view.lon0,
    tilt: _view.tilt,
    zoom: _view.zoom,
    panY: _view.panY,
  );

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return LayoutBuilder(
      builder: (context, box) {
        final size = Size(box.maxWidth, box.maxHeight);
        if (_view.size != size) {
          final wasEmpty = _view.size.isEmpty;
          _view.size = size;
          if (wasEmpty && widget.mode == MapMode.flat) _setFlatView(1, immediate: true);
        }
        return Stack(
          children: [
            Positioned.fill(
              child: RawGestureDetector(
                // Mapa przejmuje każdy dotyk: przeciąganie obraca globus zamiast przewijać ekran
                // albo przełączać zakładkę.
                gestures: {
                  EagerGestureRecognizer: GestureRecognizerFactoryWithHandlers<EagerGestureRecognizer>(
                    EagerGestureRecognizer.new,
                    (_) {},
                  ),
                },
                child: Listener(
                  key: const Key('world-map'),
                  behavior: HitTestBehavior.opaque,
                  onPointerDown: _down,
                  onPointerMove: _move,
                  onPointerUp: _up,
                  onPointerCancel: (e) => _up(e, cancelled: true),
                  onPointerSignal: (e) {
                    if (e is PointerScrollEvent) {
                      GestureBinding.instance.pointerSignalResolver.register(
                        e,
                        (s) => zoomBy(math.exp(-(s as PointerScrollEvent).scrollDelta.dy * 0.0015)),
                      );
                    }
                  },
                  onPointerPanZoomStart: (_) => _panZoomStart = _view.zoomTo,
                  onPointerPanZoomUpdate: (e) {
                    _view.zoomTo = ((_panZoomStart ?? 1) * e.scale).clamp(1.0, 8.0);
                    _drag(e.panDelta.dx, e.panDelta.dy);
                    _input();
                  },
                  child: CustomPaint(
                    size: size,
                    painter: _GlobePainter(
                      view: _view,
                      geometry: _geometry,
                      visits: widget.visits,
                      look: widget.look,
                      grain: _grain,
                      dark: dark,
                      border: Theme.of(context).scaffoldBackgroundColor,
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              right: AppSpacing.s,
              bottom: AppSpacing.s,
              child: Column(
                children: [
                  _ZoomButton(
                    key: const Key('map-zoom-in'),
                    icon: Icons.add,
                    tooltip: L.of(context).mapZoomIn,
                    onPressed: () => zoomBy(1.6),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _ZoomButton(
                    key: const Key('map-zoom-out'),
                    icon: Icons.remove,
                    tooltip: L.of(context).mapZoomOut,
                    onPressed: () => zoomBy(1 / 1.6),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({super.key, required this.icon, required this.tooltip, required this.onPressed});

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
    shape: const CircleBorder(),
    elevation: 1,
    child: IconButton(
      icon: Icon(icon, size: 20),
      tooltip: tooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
    ),
  );
}

/// Kraje jako wektory na kuli, w dwóch dokładnościach (uproszczone przy oddaleniu).
class _Geometry {
  _Geometry(List<Country> countries)
    : items = [
        for (final c in countries)
          if (c.iso != 'AQ')
            (
              iso: c.iso,
              full: [for (final r in c.rings) ringToVectors(r)],
              coarse: [for (final r in c.rings) ringToVectors(simplifyRing(r, 0.18))],
            ),
      ];

  final List<({String iso, List<Float64List> full, List<Float64List> coarse})> items;

  /// Siatka co 30°: południki i równoleżniki jako linie na kuli.
  late final List<Float64List> graticule = [
    for (var lon = -180; lon < 180; lon += 30)
      ringToVectors(
        Float32List.fromList([
          for (var lat = -80; lat <= 80; lat += 4) ...[lon.toDouble(), lat.toDouble()],
        ]),
      ),
    for (var lat = -60; lat <= 60; lat += 30)
      ringToVectors(
        Float32List.fromList([
          for (var lon = -180; lon <= 180; lon += 4) ...[lon.toDouble(), lat.toDouble()],
        ]),
      ),
  ];
}

class _GlobePainter extends CustomPainter {
  _GlobePainter({
    required this.view,
    required this.geometry,
    required this.visits,
    required this.look,
    required this.grain,
    required this.dark,
    required this.border,
  }) : super(repaint: view);

  final _View view;
  final _Geometry geometry;
  final Map<String, VisitStatus> visits;
  final MapLook look;
  final ui.Image? grain;
  final bool dark;
  final Color border;

  @override
  void paint(Canvas canvas, Size size) {
    if (size.isEmpty) return;
    final proj = GlobeProjection(
      size: size,
      t: view.t,
      lon0: view.lon0,
      tilt: view.tilt,
      zoom: view.zoom,
      panY: view.panY,
    );
    final e = proj.ease;
    final outline = proj.outline();
    final rect = Offset.zero & size;

    // Poświata wokół globusa.
    if (!proj.isFlat) {
      canvas.drawRect(
        rect,
        Paint()
          ..shader = ui.Gradient.radial(
            proj.center,
            proj.scale * 1.18,
            [AppColors.globeGlow.withValues(alpha: 0.14 * (1 - e)), AppColors.globeGlow.withValues(alpha: 0)],
            [0.76, 1],
          ),
      );
    }

    // Morze.
    canvas.drawPath(
      outline,
      Paint()
        ..shader = ui.Gradient.linear(
          Offset.zero,
          Offset(0, size.height),
          dark ? [AppColors.darkSurface, AppColors.darkSurface] : [AppColors.globeSeaTop, AppColors.globeSeaBottom],
        ),
    );

    canvas.save();
    canvas.clipPath(outline);

    // Siatka.
    final grid = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8
      ..color = AppColors.mapGrid;
    for (final line in geometry.graticule) {
      canvas.drawPath(_line(proj, line), grid);
    }

    // Kraje.
    final detailed = view.zoom >= 2.5;
    final paths = <(String, Path)>[];
    for (final c in geometry.items) {
      final p = _countryPath(proj, detailed ? c.full : c.coarse);
      if (p != null) paths.add((c.iso, p));
    }

    // Cień pod lądem (papierowy efekt).
    canvas.save();
    canvas.translate(0, 2);
    final shadow = Paint()..color = AppColors.mapShadow;
    for (final (_, p) in paths) {
      canvas.drawPath(p, shadow);
    }
    canvas.restore();

    final fill = Paint()..style = PaintingStyle.fill;
    final scratch = look == MapLook.scratch;
    final gold = Paint()
      ..shader = ui.Gradient.linear(Offset.zero, Offset(size.width, size.height), AppColors.scratchGold, const [
        0,
        0.3,
        0.5,
        0.72,
        1,
      ]);
    final grainPaint = grain == null
        ? null
        : (Paint()..shader = ImageShader(grain!, TileMode.repeated, TileMode.repeated, Matrix4.identity().storage));
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.7
      ..strokeJoin = StrokeJoin.round
      ..color = scratch ? Colors.white.withValues(alpha: 0.9) : border;
    final plannedStroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = AppColors.accent;

    for (var i = 0; i < paths.length; i++) {
      final (iso, path) = paths[i];
      final status = visits[iso];
      if (scratch) {
        if (status == VisitStatus.visited) {
          fill.color = AppColors.scratchPalette[iso.hashCode.abs() % AppColors.scratchPalette.length];
          canvas.drawPath(path, fill);
        } else {
          canvas.drawPath(path, gold);
          if (grainPaint != null) canvas.drawPath(path, grainPaint);
        }
      } else {
        fill.color = switch (status) {
          VisitStatus.visited => AppColors.primary,
          VisitStatus.planned => AppColors.accent,
          null => AppColors.unvisited,
        };
        canvas.drawPath(path, fill);
      }
      final flash = view.flashes[iso];
      if (flash != null) {
        final p = ((view.now - flash).inMilliseconds / 700).clamp(0.0, 1.0);
        canvas.drawPath(path, Paint()..color = Colors.white.withValues(alpha: (1 - p) * 0.85));
      }
      canvas.drawPath(path, stroke);
      if (scratch && status == VisitStatus.planned) canvas.drawPath(path, plannedStroke);
    }
    canvas.restore();

    // Światło i cień na kuli.
    if (!proj.isFlat) {
      final s = proj.scale, c = proj.center;
      canvas.drawPath(
        outline,
        Paint()
          ..shader = ui.Gradient.radial(
            c,
            s,
            [
              Colors.white.withValues(alpha: 0.16 * (1 - e)),
              Colors.white.withValues(alpha: 0),
              AppColors.ink.withValues(alpha: 0.16 * (1 - e)),
            ],
            [0, 0.5, 1],
            TileMode.clamp,
            null,
            c - Offset(s * 0.35, s * 0.4),
            s * 0.1,
          ),
      );
    }
    canvas.drawPath(
      outline,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.ink.withValues(alpha: 0.12),
    );
  }

  /// Linia siatki: przerwana tam, gdzie znika za globusem albo przeskakuje przez krawędź mapy.
  Path _line(GlobeProjection proj, Float64List v) {
    final path = Path();
    ProjectedPoint? prev;
    for (var i = 0; i < v.length; i += 3) {
      final p = proj.project(v[i], v[i + 1], v[i + 2], forLines: true);
      if (p == null) {
        prev = null;
        continue;
      }
      if (prev == null || (proj.ease > 0 && (p.lambda - prev.lambda).abs() > math.pi)) {
        path.moveTo(p.x, p.y);
      } else {
        path.lineTo(p.x, p.y);
      }
      prev = p;
    }
    return path;
  }

  /// Kształt kraju na ekranie albo null, gdy cały jest po drugiej stronie globusa.
  Path? _countryPath(GlobeProjection proj, List<Float64List> rings) {
    Path? path;
    final cosClip = math.cos(proj.clipAngle * math.pi / 180);
    for (final v in rings) {
      final n = v.length ~/ 3;
      if (n < 3) continue;
      final points = List<ProjectedPoint>.filled(n, const ProjectedPoint(0, 0, 0, 0));
      var visible = proj.isFlat;
      double? prevLambda;
      var minL = double.infinity, maxL = -double.infinity;
      for (var i = 0; i < n; i++) {
        final p = proj.project(v[i * 3], v[i * 3 + 1], v[i * 3 + 2], prevLambda: prevLambda)!;
        points[i] = p;
        prevLambda = p.lambda;
        if (p.lambda < minL) minL = p.lambda;
        if (p.lambda > maxL) maxL = p.lambda;
        if (!visible && _isFront(proj, v, i, cosClip)) visible = true;
      }
      if (!visible) continue;
      path ??= Path();
      path.addPolygon([for (final p in points) Offset(p.x, p.y)], true);
      if (!proj.isGlobe) {
        // Kraj przecięty krawędzią mapy rysujemy też po drugiej stronie.
        if (maxL > math.pi) path.addPolygon([for (final p in points) proj.shifted(p, -2 * math.pi)], true);
        if (minL < -math.pi) path.addPolygon([for (final p in points) proj.shifted(p, 2 * math.pi)], true);
      }
    }
    return path;
  }

  bool _isFront(GlobeProjection proj, Float64List v, int i, double cosClip) =>
      proj.project(v[i * 3], v[i * 3 + 1], v[i * 3 + 2], forLines: true) != null;

  @override
  bool shouldRepaint(_GlobePainter old) =>
      old.visits != visits ||
      old.look != look ||
      old.grain != grain ||
      old.dark != dark ||
      old.border != border ||
      old.geometry != geometry;
}
