import 'package:flutter/material.dart';

import '../../data/expenses.dart';
import '../../data/expenses_repository.dart';
import '../../data/money.dart';
import '../../theme/app_tokens.dart';

/// Nowy wydatek: kwota, kto płacił, podział po równo albo na części.
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({super.key, required this.repository, required this.ledger});

  final ExpensesRepository repository;
  final TripLedger ledger;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _title = TextEditingController();
  final _amount = TextEditingController();
  late final Map<String, TextEditingController> _parts = {
    for (final m in widget.ledger.members) m.id: TextEditingController(),
  };
  late String _paidBy = (widget.ledger.me ?? widget.ledger.members.first).id;
  late final Set<String> _included = {for (final m in widget.ledger.members) m.id};
  ExpenseCategory _category = ExpenseCategory.other;
  bool _equal = true;
  bool _saving = false;

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    for (final c in _parts.values) {
      c.dispose();
    }
    super.dispose();
  }

  int? get _amountMinor => parseAmount(_amount.text);

  /// Podział albo null, gdy dane są niepełne.
  Map<String, int>? get _shares {
    final amount = _amountMinor;
    if (amount == null || amount <= 0) return null;
    if (_equal) {
      final ids = [
        for (final m in widget.ledger.members)
          if (_included.contains(m.id)) m.id,
      ];
      return ids.isEmpty ? null : splitEqually(amount, ids);
    }
    final shares = <String, int>{};
    for (final e in _parts.entries) {
      if (e.value.text.trim().isEmpty) continue;
      final v = parseAmount(e.value.text);
      if (v == null) return null;
      if (v > 0) shares[e.key] = v;
    }
    return shares;
  }

  /// Ile groszy zostało do rozdzielenia w trybie „na części”.
  int get _remaining {
    final amount = _amountMinor ?? 0;
    final shares = _shares ?? const {};
    return amount - shares.values.fold(0, (a, b) => a + b);
  }

  bool get _valid {
    final shares = _shares;
    return _title.text.trim().isNotEmpty && shares != null && shares.isNotEmpty && (_equal || _remaining == 0);
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await widget.repository.addExpense(
        widget.ledger.trip.id,
        title: _title.text,
        paidBy: _paidBy,
        amountMinor: _amountMinor!,
        shares: _shares!,
        category: _category,
      );
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nie udało się zapisać wydatku.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final ledger = widget.ledger;
    void refresh(_) => setState(() {});
    return Scaffold(
      appBar: AppBar(title: const Text('Nowy wydatek')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.m),
        children: [
          TextField(
            controller: _title,
            maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Na co?', hintText: 'np. Kolacja'),
            onChanged: refresh,
          ),
          TextField(
            controller: _amount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Kwota',
              suffixText: ledger.trip.currency == 'PLN' ? 'zł' : ledger.trip.currency,
            ),
            onChanged: refresh,
          ),
          const SizedBox(height: AppSpacing.m),
          Wrap(
            spacing: AppSpacing.s,
            runSpacing: AppSpacing.xs,
            children: [
              for (final c in ExpenseCategory.values)
                ChoiceChip(
                  label: Text(c.label),
                  selected: c == _category,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          DropdownButtonFormField<String>(
            initialValue: _paidBy,
            decoration: const InputDecoration(labelText: 'Kto płacił?'),
            items: [for (final m in ledger.members) DropdownMenuItem(value: m.id, child: Text(m.name))],
            onChanged: (v) => setState(() => _paidBy = v ?? _paidBy),
          ),
          const SizedBox(height: AppSpacing.m),
          SegmentedButton<bool>(
            segments: const [
              ButtonSegment(value: true, label: Text('Po równo')),
              ButtonSegment(value: false, label: Text('Na części')),
            ],
            selected: {_equal},
            showSelectedIcon: false,
            onSelectionChanged: (s) => setState(() => _equal = s.first),
          ),
          const SizedBox(height: AppSpacing.s),
          if (_equal)
            for (final m in ledger.members)
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                value: _included.contains(m.id),
                title: Text(m.name),
                subtitle: _included.contains(m.id) && _shares != null
                    ? Text(ledger.format(_shares![m.id] ?? 0), style: t.bodySmall)
                    : null,
                onChanged: (v) => setState(() => v == true ? _included.add(m.id) : _included.remove(m.id)),
              )
          else ...[
            for (final m in ledger.members)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.s),
                child: TextField(
                  controller: _parts[m.id],
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(labelText: m.name, suffixText: 'zł'),
                  onChanged: refresh,
                ),
              ),
            Text(
              _remaining == 0
                  ? 'Wszystko rozdzielone'
                  : _remaining > 0
                  ? 'Zostało do rozdzielenia: ${ledger.format(_remaining)}'
                  : 'Za dużo o ${ledger.format(-_remaining)}',
              style: t.bodySmall?.copyWith(color: _remaining == 0 ? AppColors.primary : AppColors.coral),
            ),
          ],
          const SizedBox(height: AppSpacing.l),
          FilledButton(onPressed: _saving || !_valid ? null : _save, child: const Text('Zapisz wydatek')),
        ],
      ),
    );
  }
}
