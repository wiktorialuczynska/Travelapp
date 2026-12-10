/// Kwoty trzymamy w najmniejszych jednostkach waluty (grosze, centy; dla jena całe jeny),
/// jako int, żeby nie gubić groszy przy dzieleniu.

/// Waluty do wyboru przy wydatkach: wszystkie, dla których Europejski Bank Centralny podaje kurs.
const currencies = [
  'PLN', 'EUR', 'USD', 'GBP', 'CHF', 'CZK', 'HUF', 'RON', 'SEK', 'NOK', 'DKK', 'ISK', 'TRY', //
  'JPY', 'KRW', 'CNY', 'HKD', 'SGD', 'THB', 'MYR', 'IDR', 'PHP', 'INR', 'ILS', //
  'AUD', 'NZD', 'CAD', 'MXN', 'BRL', 'ZAR',
];

/// Waluty bez części dziesiętnych (norma ISO 4217).
const _noDecimals = {'JPY', 'KRW', 'ISK', 'CLP', 'VND', 'PYG', 'UGX', 'XAF', 'XOF'};

/// Ile miejsc po przecinku ma waluta: 0 dla jena, 2 dla złotego.
int currencyDecimals(String currency) => _noDecimals.contains(currency) ? 0 : 2;

/// Znak waluty pokazywany przy kwocie: „zł” dla złotego, dla innych kod.
String currencyUnit(String currency) => currency == 'PLN' ? 'zł' : currency;

/// „1 512,30 zł”, „-84,20 zł”, „19,20 EUR”, „1 500 JPY” (z twardymi spacjami, żeby kwota się nie łamała).
String formatMinor(int minor, [String currency = 'PLN']) {
  final sign = minor < 0 ? '-' : '';
  final abs = minor.abs();
  final decimals = currencyDecimals(currency);
  final scale = _pow10(decimals);
  final whole = (abs ~/ scale).toString();
  final buf = StringBuffer();
  for (var i = 0; i < whole.length; i++) {
    if (i > 0 && (whole.length - i) % 3 == 0) buf.write('\u00A0');
    buf.write(whole[i]);
  }
  if (decimals > 0) buf.write(',${(abs % scale).toString().padLeft(decimals, '0')}');
  return '$sign$buf\u00A0${currencyUnit(currency)}';
}

/// Czyta kwotę wpisaną przez człowieka: „12”, „12,5”, „1 234,56”, „12.50”. Null, gdy się nie da.
/// Dla walut bez groszy (np. JPY) przyjmuje tylko liczby całkowite.
int? parseAmount(String text, [String currency = 'PLN']) {
  final decimals = currencyDecimals(currency);
  final t = text.replaceAll(RegExp(r'[\s ]'), '').replaceAll(',', '.');
  final pattern = decimals == 0 ? r'^(\d+)$' : '^(\\d+)(?:\\.(\\d{1,$decimals}))?\$';
  final m = RegExp(pattern).firstMatch(t);
  if (m == null || m.group(1)!.length > 12) return null;
  final whole = int.parse(m.group(1)!);
  if (decimals == 0) return whole;
  final frac = (m.group(2) ?? '').padRight(decimals, '0');
  return whole * _pow10(decimals) + int.parse(frac);
}

/// Czyta kurs wymiany: „4,2311”, „0.0261”. Null, gdy niepoprawny albo nie większy od zera.
double? parseRate(String text) {
  final t = text.replaceAll(RegExp(r'[\s ]'), '').replaceAll(',', '.');
  if (!RegExp(r'^\d+(\.\d{1,8})?$').hasMatch(t)) return null;
  final v = double.parse(t);
  return v > 0 ? v : null;
}

/// Kurs do pokazania: do 4 miejsc znaczących po przecinku, z przecinkiem („4,2311”, „0,02614”).
String formatRate(double rate) {
  final digits = rate >= 1 ? 4 : (rate >= 0.01 ? 5 : 8);
  var s = rate.toStringAsFixed(digits);
  if (s.contains('.')) s = s.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
  return s.replaceAll('.', ',');
}

/// Przelicza kwotę z waluty [from] na [to] po kursie [rate] (1 [from] = rate [to]), zaokrąglając do grosza.
int convertMinor(int minor, {required String from, required String to, required double rate}) {
  if (from == to) return minor;
  final value = minor / _pow10(currencyDecimals(from)) * rate;
  return (value * _pow10(currencyDecimals(to))).round();
}

int _pow10(int n) => n == 0 ? 1 : (n == 1 ? 10 : 100);

/// Kwota do pola tekstowego, bez waluty i odstępów: „20,00”, „1500” (jeny).
String formatAmountInput(int minor, String currency) {
  final decimals = currencyDecimals(currency);
  if (decimals == 0) return '$minor';
  final scale = _pow10(decimals);
  return '${minor ~/ scale},${(minor % scale).toString().padLeft(decimals, '0')}';
}
