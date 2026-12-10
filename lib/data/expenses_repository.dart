import 'dart:convert';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import 'expenses.dart';

abstract class ExpensesRepository {
  Future<List<Trip>> trips();

  /// Nowy wyjazd; zalogowana osoba jest uczestnikiem, [guests] to imiona pozostałych.
  Future<Trip> createTrip(String name, List<String> guests, {String currency = 'PLN'});

  Future<TripLedger> ledger(String tripId);

  Future<void> addMember(String tripId, String name);

  /// Zaprasza osobę po e-mailu; [nickname] to nazwa widoczna na wyjeździe.
  /// Osoba dołącza po zalogowaniu tym adresem i przyjęciu zaproszenia. Zwraca id nowego uczestnika.
  Future<String> inviteMember(String tripId, {required String email, required String nickname});

  /// Wysyła maila z zaproszeniem do zaproszonego uczestnika [memberId], w języku [language].
  Future<InviteDelivery> sendInvite(String tripId, String memberId, {String language = 'pl'});

  /// Zaproszenia czekające na zalogowaną osobę.
  Future<List<TripInvite>> invites();

  /// Przyjęcie albo odrzucenie zaproszenia.
  Future<void> answerInvite(String memberId, {required bool accept});

  Future<void> addExpense(
    String tripId, {
    required String title,
    required String paidBy,
    required int amountMinor,
    required Map<String, int> shares,
    ExpenseCategory category = ExpenseCategory.other,
    ForeignAmount? original,
  });

  /// Nowa treść zapisanego wydatku (części podziału zastępujemy w całości).
  Future<void> updateExpense(
    String tripId,
    String expenseId, {
    required String title,
    required String paidBy,
    required int amountMinor,
    required Map<String, int> shares,
    ExpenseCategory category = ExpenseCategory.other,
    ForeignAmount? original,
  });

  Future<void> deleteExpense(String tripId, String expenseId);

  /// Budżet wyjazdu w walucie wyjazdu; null usuwa budżet.
  Future<void> setBudget(String tripId, int? budgetMinor);

  /// Kurs EBC: ile [to] kosztuje 1 [from] w dniu [day] (domyślnie dziś).
  Future<FxQuote> fxRate(String from, String to, {DateTime? day});

  /// Odczyt zdjęcia paragonu przez AI. Rzuca [ReceiptScanException].
  Future<ReceiptScan> scanReceipt(Uint8List bytes, String mimeType, {String language = 'pl'});

  Future<void> addSettlement(String tripId, Transfer transfer);
}

/// Tryb demo: wszystko w pamięci, z przykładowym wyjazdem do Lizbony.
class InMemoryExpensesRepository implements ExpensesRepository {
  InMemoryExpensesRepository({bool demo = false}) {
    if (demo) _seed();
  }

  final _trips = <String, Trip>{};
  final _members = <String, List<Member>>{};
  final _expenses = <String, List<Expense>>{};
  final _settlements = <String, List<Settlement>>{};
  var _next = 0;

  String _id() => 'id${_next++}';

  void _seed() {
    const trip = Trip(id: 'lizbona', name: 'Lizbona', budgetMinor: 300000);
    _trips[trip.id] = trip;
    _members[trip.id] = [
      const Member(id: 'me', name: 'Ty', isMe: true, hasAccount: true),
      const Member(id: 'ola', name: 'Ola', hasAccount: true),
      const Member(id: 'kuba', name: 'Kuba', hasAccount: true),
    ];
    final all = ['me', 'ola', 'kuba'];
    _expenses[trip.id] = [
      Expense(
        id: 'e1',
        title: 'Airbnb Alfama',
        paidBy: 'me',
        amountMinor: 151200,
        shares: splitEqually(151200, all),
        category: ExpenseCategory.lodging,
      ),
      Expense(
        id: 'e2',
        title: 'Kolacja w Mourarii',
        paidBy: 'kuba',
        amountMinor: 26430,
        shares: splitEqually(26430, all),
        category: ExpenseCategory.food,
      ),
      Expense(
        id: 'e3',
        title: 'Bilety Viva Viagem',
        paidBy: 'ola',
        amountMinor: 7680,
        shares: splitEqually(7680, all),
        category: ExpenseCategory.transport,
      ),
    ];
    _settlements[trip.id] = [];
  }

  @override
  Future<List<Trip>> trips() async => _trips.values.toList().reversed.toList();

  @override
  Future<Trip> createTrip(String name, List<String> guests, {String currency = 'PLN'}) async {
    final trip = Trip(id: _id(), name: name.trim(), currency: currency);
    _trips[trip.id] = trip;
    _members[trip.id] = [
      Member(id: _id(), name: 'Ty', isMe: true, hasAccount: true),
      for (final g in guests) Member(id: _id(), name: g.trim()),
    ];
    _expenses[trip.id] = [];
    _settlements[trip.id] = [];
    return trip;
  }

  @override
  Future<TripLedger> ledger(String tripId) async => TripLedger(
    trip: _trips[tripId]!,
    members: List.of(_members[tripId]!),
    expenses: List.of(_expenses[tripId]!.reversed),
    settlements: List.of(_settlements[tripId]!),
  );

  @override
  Future<void> addMember(String tripId, String name) async =>
      _members[tripId]!.add(Member(id: _id(), name: name.trim()));

  @override
  Future<String> inviteMember(String tripId, {required String email, required String nickname}) async {
    final members = _members[tripId]!;
    final e = email.trim().toLowerCase();
    if (members.any((m) => m.invitedEmail == e)) throw StateError('already_invited');
    final id = _id();
    members.add(Member(id: id, name: nickname.trim(), invitedEmail: e));
    return id;
  }

  /// Co zwraca [sendInvite]; w demo poczty nie ma, więc zaproszenie wysyła się samemu.
  InviteDelivery inviteDelivery = InviteDelivery.notConfigured;

  /// Do kogo „wysłaliśmy” maila (do testów).
  final sentInvites = <String>[];

  /// Język ostatniego maila z zaproszeniem (do testów).
  String? lastInviteLanguage;

  @override
  Future<InviteDelivery> sendInvite(String tripId, String memberId, {String language = 'pl'}) async {
    lastInviteLanguage = language;
    if (inviteDelivery == InviteDelivery.sent) sentInvites.add(memberId);
    return inviteDelivery;
  }

  /// Zaproszenia do pokazania w trybie demo/testach.
  final pendingInvites = <TripInvite>[];

  @override
  Future<List<TripInvite>> invites() async => List.of(pendingInvites);

  @override
  Future<void> answerInvite(String memberId, {required bool accept}) async {
    final invite = pendingInvites.firstWhere((i) => i.memberId == memberId);
    pendingInvites.remove(invite);
    if (!accept) return;
    _trips[invite.tripId] = Trip(id: invite.tripId, name: invite.tripName);
    _members[invite.tripId] = [Member(id: memberId, name: invite.nickname, isMe: true, hasAccount: true)];
    _expenses[invite.tripId] = [];
    _settlements[invite.tripId] = [];
  }

  @override
  Future<void> addExpense(
    String tripId, {
    required String title,
    required String paidBy,
    required int amountMinor,
    required Map<String, int> shares,
    ExpenseCategory category = ExpenseCategory.other,
    ForeignAmount? original,
  }) async {
    checkShares(amountMinor, shares);
    _expenses[tripId]!.add(
      Expense(
        id: _id(),
        title: title.trim(),
        paidBy: paidBy,
        amountMinor: amountMinor,
        shares: shares,
        category: category,
        equalSplit: looksEqual(shares),
        original: original,
      ),
    );
  }

  /// Przykładowe kursy do trybu demo (ile złotych za jednostkę).
  static const demoRatesPln = {
    'PLN': 1.0, 'EUR': 4.23, 'USD': 3.87, 'GBP': 4.98, 'CHF': 4.52, 'CZK': 0.171, 'HUF': 0.0108, //
    'JPY': 0.0252, 'THB': 0.113, 'TRY': 0.094,
  };

  @override
  Future<FxQuote> fxRate(String from, String to, {DateTime? day}) async {
    final a = demoRatesPln[from], b = demoRatesPln[to];
    if (a == null || b == null) throw StateError('fx_unavailable');
    final d = day ?? DateTime.now();
    return FxQuote(a / b, DateTime(d.year, d.month, d.day));
  }

  /// Co zwróci skan paragonu w trybie demo i testach; null to „nie paragon”.
  ReceiptScan? demoScan = const ReceiptScan(
    title: 'Pastéis de Belém',
    amountMinor: 1260,
    currency: 'EUR',
    category: ExpenseCategory.food,
  );

  /// Ile razy aplikacja prosiła o skan.
  int scans = 0;

  @override
  Future<ReceiptScan> scanReceipt(Uint8List bytes, String mimeType, {String language = 'pl'}) async {
    scans++;
    final scan = demoScan;
    if (scan == null) throw const ReceiptScanException(ReceiptScanFailure.notReceipt);
    return scan;
  }

  @override
  Future<void> updateExpense(
    String tripId,
    String expenseId, {
    required String title,
    required String paidBy,
    required int amountMinor,
    required Map<String, int> shares,
    ExpenseCategory category = ExpenseCategory.other,
    ForeignAmount? original,
  }) async {
    checkShares(amountMinor, shares);
    final list = _expenses[tripId]!;
    final i = list.indexWhere((e) => e.id == expenseId);
    if (i < 0) throw StateError('no_expense');
    list[i] = Expense(
      id: expenseId,
      title: title.trim(),
      paidBy: paidBy,
      amountMinor: amountMinor,
      shares: shares,
      category: category,
      equalSplit: looksEqual(shares),
      original: original,
    );
  }

  @override
  Future<void> deleteExpense(String tripId, String expenseId) async =>
      _expenses[tripId]!.removeWhere((e) => e.id == expenseId);

  @override
  Future<void> setBudget(String tripId, int? budgetMinor) async {
    if (budgetMinor != null && budgetMinor <= 0) throw ArgumentError('Budżet musi być większy od zera');
    _trips[tripId] = _trips[tripId]!.withBudget(budgetMinor);
  }

  @override
  Future<void> addSettlement(String tripId, Transfer t) async =>
      _settlements[tripId]!.add(Settlement(id: _id(), from: t.from, to: t.to, amountMinor: t.amountMinor));
}

/// Rozliczenia w Supabase (tabele trips, trip_members, expenses, expense_shares, settlements).
class SupabaseExpensesRepository implements ExpensesRepository {
  SupabaseExpensesRepository(this._client);

  final SupabaseClient _client;

  String? get _uid => _client.auth.currentUser?.id;

  @override
  Future<List<Trip>> trips() async {
    final rows = await _client
        .from('trips')
        .select('id, name, currency, budget_minor')
        .order('created_at', ascending: false);
    return [for (final r in rows) _trip(r)];
  }

  @override
  Future<Trip> createTrip(String name, List<String> guests, {String currency = 'PLN'}) async {
    final row = await _client
        .from('trips')
        .insert({'owner_id': _uid, 'name': name.trim(), 'currency': currency})
        .select('id, name, currency, budget_minor')
        .single();
    final trip = _trip(row);
    if (guests.isNotEmpty) {
      await _client.from('trip_members').insert([
        for (final g in guests) {'trip_id': trip.id, 'display_name': g.trim()},
      ]);
    }
    return trip;
  }

  @override
  Future<TripLedger> ledger(String tripId) async {
    final results = await Future.wait([
      _client.from('trips').select('id, name, currency, budget_minor').eq('id', tripId).single(),
      _client
          .from('trip_members')
          .select('id, user_id, display_name, invite_email')
          .eq('trip_id', tripId)
          .order('created_at'),
      _client
          .from('expenses')
          .select(
            'id, title, paid_by, amount_minor, category, original_amount_minor, original_currency, fx_rate, '
            'expense_shares(member_id, amount_minor)',
          )
          .eq('trip_id', tripId)
          .order('spent_on', ascending: false)
          .order('created_at', ascending: false),
      _client.from('settlements').select('id, from_member, to_member, amount_minor').eq('trip_id', tripId),
    ]);
    final uid = _uid;
    final memberRows = results[1] as List;
    final userIds = [for (final m in memberRows) ?m['user_id'] as String?];
    final avatars = <String, String>{};
    if (userIds.isNotEmpty) {
      final rows = await _client.from('profiles').select('id, avatar_path').inFilter('id', userIds);
      for (final r in rows) {
        final path = r['avatar_path'] as String?;
        if (path != null) avatars[r['id'] as String] = _client.storage.from('avatars').getPublicUrl(path);
      }
    }
    return TripLedger(
      trip: _trip(results[0] as Map<String, dynamic>),
      members: [
        for (final m in memberRows)
          Member(
            id: m['id'] as String,
            name: m['user_id'] == uid ? 'Ty' : m['display_name'] as String,
            isMe: m['user_id'] != null && m['user_id'] == uid,
            invitedEmail: m['invite_email'] as String?,
            avatarUrl: avatars[m['user_id']],
            hasAccount: m['user_id'] != null,
          ),
      ],
      expenses: [
        for (final e in results[2] as List)
          () {
            final shares = {
              for (final s in e['expense_shares'] as List) s['member_id'] as String: (s['amount_minor'] as num).toInt(),
            };
            return Expense(
              id: e['id'] as String,
              title: e['title'] as String,
              paidBy: e['paid_by'] as String,
              amountMinor: (e['amount_minor'] as num).toInt(),
              shares: shares,
              category: ExpenseCategory.fromDb(e['category'] as String?),
              equalSplit: looksEqual(shares),
              original: e['original_currency'] == null
                  ? null
                  : ForeignAmount(
                      amountMinor: (e['original_amount_minor'] as num).toInt(),
                      currency: e['original_currency'] as String,
                      rate: (e['fx_rate'] as num).toDouble(),
                    ),
            );
          }(),
      ],
      settlements: [
        for (final s in results[3] as List)
          Settlement(
            id: s['id'] as String,
            from: s['from_member'] as String,
            to: s['to_member'] as String,
            amountMinor: (s['amount_minor'] as num).toInt(),
          ),
      ],
    );
  }

  @override
  Future<void> addMember(String tripId, String name) =>
      _client.from('trip_members').insert({'trip_id': tripId, 'display_name': name.trim()});

  @override
  Future<String> inviteMember(String tripId, {required String email, required String nickname}) async {
    try {
      final row = await _client
          .from('trip_members')
          .insert({'trip_id': tripId, 'display_name': nickname.trim(), 'invite_email': email.trim().toLowerCase()})
          .select('id')
          .single();
      return row['id'] as String;
    } on PostgrestException catch (e) {
      if (e.code == '23505') throw StateError('already_invited');
      rethrow;
    }
  }

  @override
  Future<InviteDelivery> sendInvite(String tripId, String memberId, {String language = 'pl'}) async {
    try {
      final res = await _client.functions.invoke('send-invite', body: {'member_id': memberId, 'language': language});
      final data = res.data as Map<String, dynamic>;
      if (data['sent'] == true) return InviteDelivery.sent;
      return switch (data['reason']) {
        'not_configured' => InviteDelivery.notConfigured,
        'too_soon' => InviteDelivery.tooSoon,
        _ => InviteDelivery.failed,
      };
    } catch (_) {
      return InviteDelivery.failed;
    }
  }

  @override
  Future<List<TripInvite>> invites() async {
    final rows = await _client.rpc('my_trip_invites') as List;
    return [
      for (final r in rows)
        TripInvite(
          memberId: r['member_id'] as String,
          tripId: r['trip_id'] as String,
          tripName: r['trip_name'] as String,
          nickname: r['nickname'] as String,
          invitedBy: r['invited_by_name'] as String?,
        ),
    ];
  }

  @override
  Future<void> answerInvite(String memberId, {required bool accept}) =>
      _client.rpc('answer_trip_invite', params: {'p_member': memberId, 'p_accept': accept});

  @override
  Future<void> addExpense(
    String tripId, {
    required String title,
    required String paidBy,
    required int amountMinor,
    required Map<String, int> shares,
    ExpenseCategory category = ExpenseCategory.other,
    ForeignAmount? original,
  }) async {
    checkShares(amountMinor, shares);
    await _client.rpc(
      'add_trip_expense',
      params: {
        'p_trip': tripId,
        'p_title': title.trim(),
        'p_paid_by': paidBy,
        'p_amount_minor': amountMinor,
        'p_category': category.dbValue,
        'p_spent_on': null,
        'p_shares': [
          for (final e in shares.entries) {'member_id': e.key, 'amount_minor': e.value},
        ],
        if (original != null) ...{
          'p_original_amount_minor': original.amountMinor,
          'p_original_currency': original.currency,
          'p_fx_rate': original.rate,
        },
      },
    );
  }

  @override
  Future<FxQuote> fxRate(String from, String to, {DateTime? day}) async {
    final d = day ?? DateTime.now();
    final res = await _client.functions.invoke('fx-rate', body: {'from': from, 'to': to, 'day': _isoDay(d)});
    final data = res.data as Map<String, dynamic>;
    return FxQuote((data['rate'] as num).toDouble(), DateTime.parse(data['rateDate'] as String));
  }

  @override
  Future<ReceiptScan> scanReceipt(Uint8List bytes, String mimeType, {String language = 'pl'}) async {
    try {
      final res = await _client.functions.invoke(
        'scan-receipt',
        body: {'image': base64Encode(bytes), 'mimeType': mimeType, 'language': language},
      );
      return ReceiptScan.fromJson(res.data as Map<String, dynamic>);
    } on FunctionException catch (e) {
      final details = e.details;
      final code = details is Map ? details['error'] : null;
      throw ReceiptScanException(switch (code) {
        'not_receipt' => ReceiptScanFailure.notReceipt,
        'daily_limit' => ReceiptScanFailure.dailyLimit,
        _ => ReceiptScanFailure.failed,
      });
    } on ReceiptScanException {
      rethrow;
    } catch (_) {
      throw const ReceiptScanException(ReceiptScanFailure.failed);
    }
  }

  @override
  Future<void> updateExpense(
    String tripId,
    String expenseId, {
    required String title,
    required String paidBy,
    required int amountMinor,
    required Map<String, int> shares,
    ExpenseCategory category = ExpenseCategory.other,
    ForeignAmount? original,
  }) async {
    checkShares(amountMinor, shares);
    await _client.rpc(
      'update_trip_expense',
      params: {
        'p_expense': expenseId,
        'p_title': title.trim(),
        'p_paid_by': paidBy,
        'p_amount_minor': amountMinor,
        'p_category': category.dbValue,
        'p_shares': [
          for (final e in shares.entries) {'member_id': e.key, 'amount_minor': e.value},
        ],
        'p_original_amount_minor': original?.amountMinor,
        'p_original_currency': original?.currency,
        'p_fx_rate': original?.rate,
      },
    );
  }

  @override
  Future<void> deleteExpense(String tripId, String expenseId) => _client.from('expenses').delete().eq('id', expenseId);

  @override
  Future<void> setBudget(String tripId, int? budgetMinor) =>
      _client.rpc('set_trip_budget', params: {'p_trip': tripId, 'p_budget_minor': budgetMinor});

  @override
  Future<void> addSettlement(String tripId, Transfer t) => _client.from('settlements').insert({
    'trip_id': tripId,
    'from_member': t.from,
    'to_member': t.to,
    'amount_minor': t.amountMinor,
  });

  Trip _trip(Map<String, dynamic> r) => Trip(
    id: r['id'] as String,
    name: r['name'] as String,
    currency: (r['currency'] as String?) ?? 'PLN',
    budgetMinor: (r['budget_minor'] as num?)?.toInt(),
  );
}

/// Suma części musi równać się kwocie.
String _isoDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

void checkShares(int amountMinor, Map<String, int> shares) {
  if (amountMinor <= 0) throw ArgumentError('Kwota musi być większa od zera');
  if (shares.isEmpty) throw ArgumentError('Wybierz, między kogo dzielimy');
  final sum = shares.values.fold(0, (a, b) => a + b);
  if (sum != amountMinor) throw ArgumentError('Części ($sum) nie sumują się do kwoty ($amountMinor)');
}

/// Czy wygląda na podział po równo (różnice najwyżej grosz).
bool looksEqual(Map<String, int> shares) {
  if (shares.isEmpty) return true;
  final values = shares.values.where((v) => v > 0);
  if (values.isEmpty) return true;
  final min = values.reduce((a, b) => a < b ? a : b);
  final max = values.reduce((a, b) => a > b ? a : b);
  return max - min <= 1;
}
