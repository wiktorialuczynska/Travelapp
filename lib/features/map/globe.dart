import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

/// Odwzorowanie mapy, które płynnie przechodzi z globusa (ortograficzne) w płaską mapę (Equal Earth).
///
/// [t] = 0 to globus, [t] = 1 to płaska mapa; wartości pomiędzy to animacja przejścia.
/// Obrót: [lon0] przesuwa długość geograficzną (środek widoku to −lon0), [tilt] pochyla globus
/// (środek widoku to szerokość −tilt). Wszystkie kąty w stopniach.
class GlobeProjection {
  GlobeProjection({required this.size, this.t = 0, this.lon0 = 0, this.tilt = 0, this.zoom = 1, this.panY = 0}) {
    final e = ease;
    final radius = math.min(size.width, size.height) * globeRadiusFactor;
    final flat = size.width / flatWidthDivisor;
    scale = _lerp(radius, flat, e) * zoom;
    center = Offset(size.width / 2, size.height / 2 + panY * e);
    final l0 = lon0 * _deg, d = tilt * (1 - e) * _deg;
    _cosL0 = math.cos(l0);
    _sinL0 = math.sin(l0);
    _cosD = math.cos(d);
    _sinD = math.sin(d);
    // Jak daleko od środka widać kulę: na globusie 90°, przy przejściu coraz dalej.
    clipAngle = 90 + 89.5 * e;
    _cosClip = math.cos(clipAngle * _deg);
    _sinClip = math.sin(clipAngle * _deg);
  }

  /// Promień globusa jako część krótszego boku.
  static const globeRadiusFactor = 0.42;

  /// Płaska mapa przy zoomie 1 ma szerokość ok. 95% ekranu.
  static const flatWidthDivisor = 5.7;

  final Size size;
  final double t, lon0, tilt, zoom, panY;
  late final double scale;
  late final Offset center;
  late final double clipAngle;
  late final double _cosL0, _sinL0, _cosD, _sinD, _cosClip, _sinClip;

  /// Krzywa przejścia (wolny start i koniec).
  double get ease => easeInOutCubic(t);

  bool get isGlobe => t <= 0.001;
  bool get isFlat => t >= 0.999;

  /// Rzut punktu na kuli (wektor jednostkowy x, y, z) na ekran.
  /// Punkty za widoczną częścią kuli są dociągane do jej brzegu, a przy [forLines] zwracają null.
  /// [prevLambda] służy do „rozwijania” długości, żeby kształty nie przeskakiwały przez krawędź mapy.
  ProjectedPoint? project(double x, double y, double z, {double? prevLambda, bool forLines = false}) {
    final x1 = x * _cosL0 - y * _sinL0;
    final y1 = x * _sinL0 + y * _cosL0;
    var x2 = x1 * _cosD - z * _sinD;
    var y2 = y1;
    var z2 = z * _cosD + x1 * _sinD;
    if (!isFlat && x2 < _cosClip) {
      if (forLines) return null;
      final n = math.sqrt(y2 * y2 + z2 * z2);
      if (n < 1e-9) {
        y2 = _sinClip;
        z2 = 0;
      } else {
        y2 = _sinClip * y2 / n;
        z2 = _sinClip * z2 / n;
      }
      x2 = _cosClip;
    }
    final e = ease;
    if (e <= 0.0001) {
      return ProjectedPoint(center.dx + scale * y2, center.dy - scale * z2, 0, 0);
    }
    var lambda = math.atan2(y2, x2);
    if (prevLambda != null) lambda += 2 * math.pi * ((prevLambda - lambda) / (2 * math.pi)).roundToDouble();
    final phi = math.asin(z2.clamp(-1.0, 1.0));
    final f = equalEarthFactor(phi);
    final ex = lambda * f.$1, ey = f.$2;
    final px = _lerp(y2, ex, e), py = _lerp(z2, ey, e);
    return ProjectedPoint(center.dx + scale * px, center.dy - scale * py, lambda, f.$1);
  }

  /// Ten sam punkt płaskiej mapy przesunięty o pełen obrót (kopia przy krawędzi mapy).
  Offset shifted(ProjectedPoint p, double byLambda) => Offset(p.x + scale * byLambda * p.factor * ease, p.y);

  /// Punkt podany już w układzie obróconym (λ, φ w radianach) → ekran.
  Offset _rotatedToScreen(double lambda, double phi) {
    final e = ease;
    final c = math.cos(phi);
    final f = equalEarthFactor(phi);
    final px = _lerp(c * math.sin(lambda), lambda * f.$1, e);
    final py = _lerp(math.sin(phi), f.$2, e);
    return Offset(center.dx + scale * px, center.dy - scale * py);
  }

  /// Obrys widocznej części świata: koło globusa, owal płaskiej mapy, a w trakcie przejścia
  /// owal z „wcięciami” po bokach (tam jest jeszcze niewidoczna tylna strona kuli).
  Path outline() {
    if (isGlobe) return Path()..addOval(Rect.fromCircle(center: center, radius: scale));
    final pts = <Offset>[];
    const n = 48;
    // Gdzie granica widoczności przecina krawędź mapy (λ = ±π).
    final top = isFlat ? 0.0 : math.pi - clipAngle * _deg;
    void edge(double lambda, double from, double to) {
      for (var i = 0; i <= n; i++) {
        pts.add(_rotatedToScreen(lambda, from + (to - from) * i / n));
      }
    }

    void pole(double phi, double from, double to) {
      for (var i = 0; i <= n; i++) {
        pts.add(_rotatedToScreen(from + (to - from) * i / n, phi));
      }
    }

    void bite(double fromA, double toA, bool left) {
      if (isFlat) return;
      for (var i = 0; i <= n; i++) {
        final a = fromA + (toA - fromA) * i / n;
        final y2 = _sinClip * math.cos(a), z2 = _sinClip * math.sin(a);
        var lambda = math.atan2(y2, _cosClip);
        if (left && lambda > 0) lambda -= 2 * math.pi;
        if (!left && lambda < 0) lambda += 2 * math.pi;
        pts.add(_rotatedToScreen(lambda, math.asin(z2.clamp(-1.0, 1.0))));
      }
    }

    edge(math.pi, top, math.pi / 2);
    pole(math.pi / 2, math.pi, -math.pi);
    edge(-math.pi, math.pi / 2, top);
    bite(math.pi / 2, 3 * math.pi / 2, true);
    edge(-math.pi, -top, -math.pi / 2);
    pole(-math.pi / 2, -math.pi, math.pi);
    edge(math.pi, -math.pi / 2, -top);
    bite(-math.pi / 2, math.pi / 2, false);
    return Path()..addPolygon(pts, true);
  }

  (double, double, double) _unrotate(double x2, double y2, double z2) {
    final x1 = x2 * _cosD + z2 * _sinD;
    final z1 = -x2 * _sinD + z2 * _cosD;
    final y1 = y2;
    return (x1 * _cosL0 + y1 * _sinL0, -x1 * _sinL0 + y1 * _cosL0, z1);
  }

  /// Punkt ekranu → (długość, szerokość) w stopniach; null poza kulą lub mapą albo w trakcie przejścia.
  (double, double)? invert(Offset p) {
    final px = (p.dx - center.dx) / scale, py = -(p.dy - center.dy) / scale;
    if (isGlobe) {
      final r2 = px * px + py * py;
      if (r2 > 1) return null;
      final v = _unrotate(math.sqrt(1 - r2), px, py);
      return (math.atan2(v.$2, v.$1) / _deg, math.asin(v.$3.clamp(-1.0, 1.0)) / _deg);
    }
    if (isFlat) {
      final ll = invertEqualEarth(px, py);
      if (ll == null) return null;
      final v = _unrotate(math.cos(ll.$2) * math.cos(ll.$1), math.cos(ll.$2) * math.sin(ll.$1), math.sin(ll.$2));
      return (math.atan2(v.$2, v.$1) / _deg, math.asin(v.$3.clamp(-1.0, 1.0)) / _deg);
    }
    return null;
  }
}

/// Punkt na ekranie; [lambda] i [factor] pozwalają przesunąć go o pełen obrót na płaskiej mapie.
class ProjectedPoint {
  const ProjectedPoint(this.x, this.y, this.lambda, this.factor);
  final double x, y, lambda, factor;
}

const _deg = math.pi / 180;

double _lerp(double a, double b, double t) => a + (b - a) * t;

double easeInOutCubic(double t) {
  final v = t.clamp(0.0, 1.0);
  return v < 0.5 ? 4 * v * v * v : 1 - math.pow(-2 * v + 2, 3) / 2;
}

// Equal Earth (Šavrič, Patterson, Jenny 2018).
const _a1 = 1.340264, _a2 = -0.081106, _a3 = 0.000893, _a4 = 0.003796;
final _m = math.sqrt(3) / 2;

/// Dla szerokości [phi] (radiany): (x / λ, y) w odwzorowaniu Equal Earth.
(double, double) equalEarthFactor(double phi) {
  final l = math.asin(_m * math.sin(phi)), l2 = l * l, l6 = l2 * l2 * l2;
  final x = math.cos(l) / (_m * (_a1 + 3 * _a2 * l2 + l6 * (7 * _a3 + 9 * _a4 * l2)));
  final y = l * (_a1 + _a2 * l2 + l6 * (_a3 + _a4 * l2));
  return (x, y);
}

/// Odwrotność Equal Earth: (x, y) → (λ, φ) w radianach; null poza mapą.
(double, double)? invertEqualEarth(double x, double y) {
  var l = y;
  for (var i = 0; i < 12; i++) {
    final l2 = l * l, l6 = l2 * l2 * l2;
    final fy = l * (_a1 + _a2 * l2 + l6 * (_a3 + _a4 * l2)) - y;
    final fpy = _a1 + 3 * _a2 * l2 + l6 * (7 * _a3 + 9 * _a4 * l2);
    final delta = fy / fpy;
    l -= delta;
    if (delta.abs() < 1e-12) break;
  }
  final s = math.sin(l) / _m;
  if (s.abs() > 1) return null;
  final l2 = l * l, l6 = l2 * l2 * l2;
  final lambda = _m * x * (_a1 + 3 * _a2 * l2 + l6 * (7 * _a3 + 9 * _a4 * l2)) / math.cos(l);
  if (lambda.abs() > math.pi) return null;
  return (lambda, math.asin(s));
}

/// Obrys (pierścień) w postaci wektorów jednostkowych na kuli: [x0, y0, z0, x1, ...].
Float64List ringToVectors(Float32List lonLat) {
  final n = lonLat.length ~/ 2;
  final out = Float64List(n * 3);
  for (var i = 0; i < n; i++) {
    final lon = lonLat[i * 2] * _deg, lat = lonLat[i * 2 + 1] * _deg;
    final c = math.cos(lat);
    out[i * 3] = c * math.cos(lon);
    out[i * 3 + 1] = c * math.sin(lon);
    out[i * 3 + 2] = math.sin(lat);
  }
  return out;
}

/// Upraszcza obrys (Douglas–Peucker, tolerancja w stopniach); małe wyspy zostawia bez zmian.
Float32List simplifyRing(Float32List r, double tolerance) {
  final n = r.length ~/ 2;
  if (n <= 8) return r;
  final keep = List<bool>.filled(n, false);
  keep[0] = keep[n - 1] = true;
  final stack = <(int, int)>[(0, n - 1)];
  final tol2 = tolerance * tolerance;
  while (stack.isNotEmpty) {
    final (a, b) = stack.removeLast();
    final ax = r[a * 2], ay = r[a * 2 + 1], bx = r[b * 2], by = r[b * 2 + 1];
    final dx = bx - ax, dy = by - ay, len2 = dx * dx + dy * dy;
    var best = -1.0;
    var idx = -1;
    for (var i = a + 1; i < b; i++) {
      final px = r[i * 2] - ax, py = r[i * 2 + 1] - ay;
      double d2;
      if (len2 == 0) {
        d2 = px * px + py * py;
      } else {
        final u = ((px * dx + py * dy) / len2).clamp(0.0, 1.0);
        final qx = px - u * dx, qy = py - u * dy;
        d2 = qx * qx + qy * qy;
      }
      if (d2 > best) {
        best = d2;
        idx = i;
      }
    }
    if (idx >= 0 && best > tol2) {
      keep[idx] = true;
      stack
        ..add((a, idx))
        ..add((idx, b));
    }
  }
  final count = keep.where((k) => k).length;
  if (count < 4) return r;
  final out = Float32List(count * 2);
  var j = 0;
  for (var i = 0; i < n; i++) {
    if (!keep[i]) continue;
    out[j++] = r[i * 2];
    out[j++] = r[i * 2 + 1];
  }
  return out;
}
