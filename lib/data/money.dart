/// Kwoty trzymamy w groszach (int), żeby nie gubić groszy przy dzieleniu.

/// „1 512,30 zł”, „-84,20 zł”. Dla innych walut kod na końcu: „19,20 EUR”.
String formatMinor(int minor, [String currency = 'PLN']) {
  final sign = minor < 0 ? '-' : '';
  final abs = minor.abs();
  final whole = (abs ~/ 100).toString();
  final buf = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buf.write(' ');
    buf.write(whole[i]);
  }
  final cents = (abs % 100).toString().padLeft(2, '0');
  final unit = currency == 'PLN' ? 'zł' : currency;
  return '$sign$buf,$cents $unit';
}

/// Czyta kwotę wpisaną przez człowieka: „12”, „12,5”, „1 234,56”, „12.50”. Null, gdy się nie da.
int? parseAmount(String text) {
  final t = text.replaceAll(RegExp(r'[\s ]'), '').replaceAll(',', '.');
  final m = RegExp(r'^(\d+)(?:\.(\d{1,2}))?$').firstMatch(t);
  if (m == null) return null;
  final whole = int.parse(m.group(1)!);
  final frac = (m.group(2) ?? '').padRight(2, '0');
  return whole * 100 + int.parse(frac);
}
