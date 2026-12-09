import 'package:flutter/material.dart';

import '../../data/expenses.dart';
import '../../data/expenses_repository.dart';
import '../../theme/app_tokens.dart';
import 'add_expense_screen.dart';

/// Jeden wyjazd: saldo, przelewy do zrobienia i lista wydatków.
class TripScreen extends StatefulWidget {
  const TripScreen({super.key, required this.repository, required this.tripId});

  final ExpensesRepository repository;
  final String tripId;

  @override
  State<TripScreen> createState() => _TripScreenState();
}

class _TripScreenState extends State<TripScreen> {
  TripLedger? _ledger;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final ledger = await widget.repository.ledger(widget.tripId);
      if (mounted) {
        setState(() {
          _ledger = ledger;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = e);
    }
  }

  Future<void> _guard(Future<void> Function() action, String failMessage) async {
    try {
      await action();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failMessage)));
    }
    await _load();
  }

  Future<void> _addExpense(TripLedger ledger) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddExpenseScreen(repository: widget.repository, ledger: ledger),
      ),
    );
    if (saved == true) await _load();
  }

  Future<void> _settle(TripLedger ledger, Transfer t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Oznaczyć jako spłacone?'),
        content: Text('${ledger.member(t.from).name} → ${ledger.member(t.to).name}: ${ledger.format(t.amountMinor)}'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Anuluj')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Spłacone')),
        ],
      ),
    );
    if (ok == true) await _guard(() => widget.repository.addSettlement(ledger.trip.id, t), 'Nie udało się zapisać.');
  }

  Future<void> _addMember(TripLedger ledger) async {
    final controller = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Dodaj osobę'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 40,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Imię'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Anuluj')),
          FilledButton(onPressed: () => Navigator.pop(context, controller.text), child: const Text('Dodaj')),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.trim().isEmpty) return;
    await _guard(() => widget.repository.addMember(ledger.trip.id, name), 'Nie udało się dodać osoby.');
  }

  Future<void> _delete(TripLedger ledger, Expense e) =>
      _guard(() => widget.repository.deleteExpense(ledger.trip.id, e.id), 'Nie udało się usunąć wydatku.');

  @override
  Widget build(BuildContext context) {
    final ledger = _ledger;
    return Scaffold(
      appBar: AppBar(
        title: Text(ledger?.trip.name ?? ''),
        actions: [
          if (ledger != null)
            IconButton(
              tooltip: 'Dodaj osobę',
              icon: const Icon(Icons.person_add_alt_1_outlined),
              onPressed: () => _addMember(ledger),
            ),
        ],
      ),
      floatingActionButton: ledger == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _addExpense(ledger),
              icon: const Icon(Icons.add),
              label: const Text('Dodaj wydatek'),
            ),
      body: ledger == null
          ? Center(
              child: _error == null
                  ? const CircularProgressIndicator()
                  : TextButton(onPressed: _load, child: const Text('Nie udało się wczytać. Spróbuj ponownie')),
            )
          : RefreshIndicator(onRefresh: _load, child: _body(context, ledger)),
    );
  }

  Widget _body(BuildContext context, TripLedger ledger) {
    final t = Theme.of(context).textTheme;
    final transfers = ledger.transfers;
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.s, AppSpacing.m, 96),
      children: [
        Text(
          '${ledger.members.length} ${peopleLabel(ledger.members.length)} · razem ${ledger.format(ledger.totalMinor)}',
          style: t.bodySmall,
        ),
        const SizedBox(height: AppSpacing.s),
        BalanceCard(ledger: ledger),
        if (transfers.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.m),
          Text('Do oddania', style: t.titleMedium),
          for (final tr in transfers)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text('${ledger.member(tr.from).name} → ${ledger.member(tr.to).name}'),
              subtitle: Text(ledger.format(tr.amountMinor)),
              trailing: OutlinedButton(onPressed: () => _settle(ledger, tr), child: const Text('Spłacone')),
            ),
        ],
        const SizedBox(height: AppSpacing.m),
        Text('Wydatki', style: t.titleMedium),
        if (ledger.expenses.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
            child: Text('Brak wydatków. Dodaj pierwszy przyciskiem na dole.', style: t.bodySmall),
          ),
        for (final e in ledger.expenses)
          Dismissible(
            key: ValueKey(e.id),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: AppSpacing.m),
              color: AppColors.coral,
              child: const Icon(Icons.delete_outline, color: Colors.white),
            ),
            confirmDismiss: (_) => showDialog<bool>(
              context: context,
              builder: (context) => AlertDialog(
                title: Text('Usunąć „${e.title}”?'),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Anuluj')),
                  FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Usuń')),
                ],
              ),
            ),
            onDismissed: (_) => _delete(ledger, e),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(e.title, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Text(
                'Płaci: ${ledger.member(e.paidBy).name} · ${e.equalSplit ? 'po równo' : 'na części'}',
                style: t.bodySmall,
              ),
              trailing: Text(ledger.format(e.amountMinor), style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
            ),
          ),
      ],
    );
  }
}

/// Karta z saldem zalogowanej osoby.
class BalanceCard extends StatelessWidget {
  const BalanceCard({super.key, required this.ledger});

  final TripLedger ledger;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final me = ledger.me;
    final balance = me == null ? 0 : ledger.balances[me.id] ?? 0;
    final (label, amount) = switch (balance) {
      > 0 => ('Dostaniesz łącznie', ledger.format(balance)),
      < 0 => ('Do oddania łącznie', ledger.format(-balance)),
      _ => ('Twoje saldo', 'Wszystko rozliczone'),
    };
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          Text(amount, style: t.headlineMedium?.copyWith(color: Colors.white)),
        ],
      ),
    );
  }
}

/// „1 osoba”, „3 osoby”, „5 osób”, „22 osoby”.
String peopleLabel(int n) {
  if (n == 1) return 'osoba';
  final last = n % 10, lastTwo = n % 100;
  if (last >= 2 && last <= 4 && (lastTwo < 12 || lastTwo > 14)) return 'osoby';
  return 'osób';
}
