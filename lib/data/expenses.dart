import 'money.dart';

/// Wspólny wyjazd do rozliczeń.
class Trip {
  const Trip({required this.id, required this.name, this.currency = 'PLN', this.budgetMinor});

  final String id;
  final String name;
  final String currency;

  /// Budżet całego wyjazdu w walucie wyjazdu; null, gdy nie ustawiony.
  final int? budgetMinor;

  Trip withBudget(int? budgetMinor) => Trip(id: id, name: name, currency: currency, budgetMinor: budgetMinor);
}

/// Uczestnik: osoba z kontem, gość (tylko imię) albo zaproszona osoba (nick + e-mail).
class Member {
  const Member({
    required this.id,
    required this.name,
    this.isMe = false,
    this.invitedEmail,
    this.avatarUrl,
    this.hasAccount = false,
  });

  final String id;
  final String name;

  /// Zalogowana osoba.
  final bool isMe;

  /// Adres, na który czeka zaproszenie (osoba jeszcze nie dołączyła).
  final String? invitedEmail;

  /// Zdjęcie profilowe osoby z kontem.
  final String? avatarUrl;

  /// Osoba z kontem (nie gość dopisany z imienia): może np. udostępniać lokalizację.
  final bool hasAccount;

  bool get isInvited => invitedEmail != null;
}

/// Zaproszenie na wyjazd czekające na zalogowaną osobę.
class TripInvite {
  const TripInvite({
    required this.memberId,
    required this.tripId,
    required this.tripName,
    required this.nickname,
    this.invitedBy,
  });

  final String memberId;
  final String tripId;
  final String tripName;

  /// Nick nadany przez osobę zapraszającą.
  final String nickname;
  final String? invitedBy;
}

/// Sprawdza adres e-mail zaproszenia.
bool isValidEmail(String text) => RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(text.trim());

enum ExpenseCategory {
  food('food', 'Jedzenie'),
  lodging('lodging', 'Nocleg'),
  transport('transport', 'Transport'),
  tickets('tickets', 'Bilety'),
  shopping('shopping', 'Zakupy'),
  other('other', 'Inne');

  const ExpenseCategory(this.dbValue, this.label);
  final String dbValue;
  final String label;

  static ExpenseCategory fromDb(String? v) =>
      values.firstWhere((c) => c.dbValue == v, orElse: () => ExpenseCategory.other);
}

class Expense {
  const Expense({
    required this.id,
    required this.title,
    required this.paidBy,
    required this.amountMinor,
    required this.shares,
    this.category = ExpenseCategory.other,
    this.equalSplit = true,
    this.original,
  });

  final String id;
  final String title;
  final String paidBy;

  /// Kwota w walucie wyjazdu; z niej liczymy salda.
  final int amountMinor;

  /// Kwota w walucie, w której naprawdę płacono, gdy inna niż waluta wyjazdu.
  final ForeignAmount? original;

  /// member id → ile grosze winien z tego wydatku. Suma = amountMinor.
  final Map<String, int> shares;
  final ExpenseCategory category;
  final bool equalSplit;
}

/// Kwota w obcej walucie i kurs, po którym przeliczyliśmy ją na walutę wyjazdu.
class ForeignAmount {
  const ForeignAmount({required this.amountMinor, required this.currency, required this.rate});

  final int amountMinor;
  final String currency;

  /// 1 [currency] = [rate] w walucie wyjazdu.
  final double rate;
}

/// Kurs z Europejskiego Banku Centralnego; [date] to dzień publikacji (w weekend: ostatni dzień roboczy).
class FxQuote {
  const FxQuote(this.rate, this.date);

  final double rate;
  final DateTime date;
}

/// Dane wydatku odczytane z paragonu; człowiek sprawdza je przed zapisem.
class ReceiptScan {
  const ReceiptScan({required this.title, required this.amountMinor, required this.currency, required this.category});

  final String title;

  /// Kwota w groszach (albo najmniejszych jednostkach) waluty z paragonu.
  final int amountMinor;
  final String currency;
  final ExpenseCategory category;

  /// Odpowiedź funkcji scan-receipt: kwota jako liczba w walucie paragonu.
  factory ReceiptScan.fromJson(Map<String, dynamic> j) {
    final currency = j['currency'] as String;
    final factor = currencyDecimals(currency) == 0 ? 1 : 100;
    return ReceiptScan(
      title: (j['title'] as String?) ?? '',
      amountMinor: ((j['total'] as num) * factor).round(),
      currency: currency,
      category: ExpenseCategory.fromDb(j['category'] as String?),
    );
  }
}

/// Dlaczego paragonu nie udało się odczytać.
enum ReceiptScanFailure {
  /// Na zdjęciu nie ma paragonu albo nie widać sumy.
  notReceipt,

  /// Wyczerpany dzienny limit skanów.
  dailyLimit,

  /// Inny błąd (sieć, AI, brak klucza).
  failed,
}

class ReceiptScanException implements Exception {
  const ReceiptScanException(this.reason);

  final ReceiptScanFailure reason;
}

/// Wynik wysyłki maila z zaproszeniem.
enum InviteDelivery {
  /// Mail wysłany.
  sent,

  /// Serwer nie ma ustawionej poczty: zaproszenie trzeba wysłać samemu.
  notConfigured,

  /// Mail do tej osoby wyszedł przed chwilą (limit: raz na 10 minut).
  tooSoon,

  /// Nie udało się (sieć, limit dzienny, błąd poczty).
  failed,
}

/// Spłata: [from] oddał [to] pieniądze.
class Settlement {
  const Settlement({required this.id, required this.from, required this.to, required this.amountMinor});

  final String id;
  final String from;
  final String to;
  final int amountMinor;
}

/// Przelew, który wyrówna saldo.
class Transfer {
  const Transfer(this.from, this.to, this.amountMinor);

  final String from;
  final String to;
  final int amountMinor;

  @override
  bool operator ==(Object other) =>
      other is Transfer && other.from == from && other.to == to && other.amountMinor == amountMinor;

  @override
  int get hashCode => Object.hash(from, to, amountMinor);

  @override
  String toString() => 'Transfer($from → $to: $amountMinor)';
}

/// Wszystko o jednym wyjeździe.
class TripLedger {
  const TripLedger({required this.trip, required this.members, this.expenses = const [], this.settlements = const []});

  final Trip trip;
  final List<Member> members;
  final List<Expense> expenses;
  final List<Settlement> settlements;

  Member member(String id) => members.firstWhere(
    (m) => m.id == id,
    orElse: () => Member(id: id, name: '?'),
  );

  Member? get me => members.where((m) => m.isMe).firstOrNull;

  Map<String, int> get balances => computeBalances(members.map((m) => m.id), expenses, settlements);

  List<Transfer> get transfers => settleUp(balances);

  int get totalMinor => expenses.fold(0, (sum, e) => sum + e.amountMinor);

  String format(int minor) => formatMinor(minor, trip.currency);
}

/// Dzieli kwotę po równo. Grosze, które zostają, dostają kolejno pierwsze osoby,
/// więc suma zawsze się zgadza (100 zł na 3 = 33,34 + 33,33 + 33,33).
Map<String, int> splitEqually(int amountMinor, List<String> memberIds) {
  if (memberIds.isEmpty) throw ArgumentError('Brak osób do podziału');
  final base = amountMinor ~/ memberIds.length;
  final rest = amountMinor % memberIds.length;
  return {for (var i = 0; i < memberIds.length; i++) memberIds[i]: base + (i < rest ? 1 : 0)};
}

/// Saldo każdej osoby w groszach: dodatnie = inni są jej winni, ujemne = ona jest winna.
Map<String, int> computeBalances(Iterable<String> memberIds, List<Expense> expenses, List<Settlement> settlements) {
  final b = {for (final id in memberIds) id: 0};
  for (final e in expenses) {
    b[e.paidBy] = (b[e.paidBy] ?? 0) + e.amountMinor;
    e.shares.forEach((id, share) => b[id] = (b[id] ?? 0) - share);
  }
  for (final s in settlements) {
    b[s.from] = (b[s.from] ?? 0) + s.amountMinor;
    b[s.to] = (b[s.to] ?? 0) - s.amountMinor;
  }
  return b;
}

/// Jak najmniej przelewów, żeby wszyscy byli na zero: największy dłużnik płaci największemu wierzycielowi.
List<Transfer> settleUp(Map<String, int> balances) {
  final creditors = [
    for (final e in balances.entries)
      if (e.value > 0) MapEntry(e.key, e.value),
  ];
  final debtors = [
    for (final e in balances.entries)
      if (e.value < 0) MapEntry(e.key, -e.value),
  ];
  int byAmount(MapEntry<String, int> a, MapEntry<String, int> b) =>
      b.value != a.value ? b.value.compareTo(a.value) : a.key.compareTo(b.key);
  creditors.sort(byAmount);
  debtors.sort(byAmount);

  final result = <Transfer>[];
  var i = 0, j = 0;
  var owed = creditors.isEmpty ? 0 : creditors[0].value;
  var owes = debtors.isEmpty ? 0 : debtors[0].value;
  while (i < debtors.length && j < creditors.length) {
    final pay = owes < owed ? owes : owed;
    result.add(Transfer(debtors[i].key, creditors[j].key, pay));
    owes -= pay;
    owed -= pay;
    if (owes == 0 && ++i < debtors.length) owes = debtors[i].value;
    if (owed == 0 && ++j < creditors.length) owed = creditors[j].value;
  }
  return result;
}
