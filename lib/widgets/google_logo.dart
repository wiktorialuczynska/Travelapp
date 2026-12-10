import 'package:flutter/widgets.dart';

/// Kolorowe logo „G” Google do przycisku „Kontynuuj z Google”.
///
/// Rysowane z oficjalnych ścieżek SVG (siatka 48×48), więc nie potrzeba pliku
/// graficznego ani dodatkowej paczki. Zgodnie z zasadami marki Google logo
/// nie zmienia kolorów i stoi na jasnym tle.
class GoogleLogo extends StatelessWidget {
  const GoogleLogo({super.key, this.size = 18});

  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: const CustomPaint(painter: GoogleLogoPainter()),
  );
}

class GoogleLogoPainter extends CustomPainter {
  const GoogleLogoPainter();

  static const _parts = <(int, String)>[
    (
      0xFFEA4335,
      'M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22'
          'l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z',
    ),
    (
      0xFF4285F4,
      'M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6'
          'c4.51-4.18 7.09-10.36 7.09-17.65z',
    ),
    (
      0xFFFBBC05,
      'M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24'
          'c0 3.88.92 7.54 2.56 10.78l7.97-6.19z',
    ),
    (
      0xFF34A853,
      'M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91'
          'l-7.98 6.19C6.51 42.62 14.62 48 24 48z',
    ),
  ];

  static final List<(Color, Path)> _paths = [for (final (c, d) in _parts) (Color(c), parseSvgPath(d))];

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 48, size.height / 48);
    for (final (color, path) in _paths) {
      canvas.drawPath(path, Paint()..color = color);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(GoogleLogoPainter oldDelegate) => false;
}

/// Minimalny parser ścieżek SVG: polecenia M, L, H, V, C, S, Z (wielkie i małe litery).
/// Wystarcza do logo powyżej; inne polecenia zgłaszają błąd.
Path parseSvgPath(String d) {
  final tokens = RegExp(r'[A-Za-z]|-?(?:\d+\.?\d*|\.\d+)').allMatches(d).map((m) => m[0]!).toList();
  final path = Path();
  var i = 0;
  var cmd = '';
  var x = 0.0, y = 0.0, startX = 0.0, startY = 0.0;
  double? lastCtrlX, lastCtrlY;
  double next() => double.parse(tokens[i++]);
  bool hasNumber() => i < tokens.length && !RegExp('[A-Za-z]').hasMatch(tokens[i]);

  while (i < tokens.length) {
    if (!hasNumber()) cmd = tokens[i++];
    final rel = cmd == cmd.toLowerCase();
    final ox = rel ? x : 0.0, oy = rel ? y : 0.0;
    switch (cmd.toUpperCase()) {
      case 'M':
        x = ox + next();
        y = oy + next();
        startX = x;
        startY = y;
        path.moveTo(x, y);
        // Kolejne pary po M to odcinki L.
        cmd = rel ? 'l' : 'L';
        lastCtrlX = null;
      case 'L':
        x = ox + next();
        y = oy + next();
        path.lineTo(x, y);
        lastCtrlX = null;
      case 'H':
        x = ox + next();
        path.lineTo(x, y);
        lastCtrlX = null;
      case 'V':
        y = oy + next();
        path.lineTo(x, y);
        lastCtrlX = null;
      case 'C':
        final x1 = ox + next(), y1 = oy + next(), x2 = ox + next(), y2 = oy + next();
        x = ox + next();
        y = oy + next();
        path.cubicTo(x1, y1, x2, y2, x, y);
        lastCtrlX = x2;
        lastCtrlY = y2;
      case 'S':
        // Pierwszy punkt kontrolny to odbicie poprzedniego.
        final x1 = lastCtrlX == null ? x : 2 * x - lastCtrlX;
        final y1 = lastCtrlY == null || lastCtrlX == null ? y : 2 * y - lastCtrlY;
        final x2 = ox + next(), y2 = oy + next();
        x = ox + next();
        y = oy + next();
        path.cubicTo(x1, y1, x2, y2, x, y);
        lastCtrlX = x2;
        lastCtrlY = y2;
      case 'Z':
        path.close();
        x = startX;
        y = startY;
        lastCtrlX = null;
        if (hasNumber()) throw FormatException('Liczba po Z w ścieżce SVG: $d');
      default:
        throw FormatException('Nieobsługiwane polecenie ścieżki SVG: $cmd');
    }
  }
  return path;
}
