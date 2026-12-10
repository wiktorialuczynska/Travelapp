import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/expenses.dart';
import '../../data/expenses_repository.dart';
import '../../data/money.dart';
import '../../l10n/app_localizations.dart';
import 'labels.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/avatar.dart';

/// Nowy wydatek albo poprawka zapisanego ([expense]): kwota (także w obcej walucie, z kursem EBC),
/// kto płacił, podział po równo albo na części.
class AddExpenseScreen extends StatefulWidget {
  const AddExpenseScreen({
    super.key,
    required this.repository,
    required this.ledger,
    this.expense,
    this.pickReceipt = pickReceiptPhoto,
  });

  final ExpensesRepository repository;
  final TripLedger ledger;

  /// Zdjęcie paragonu (aparat albo galeria); w testach podmieniane.
  final Future<PickedPhoto?> Function({required bool camera}) pickReceipt;

  /// Wydatek do poprawienia; null przy nowym.
  final Expense? expense;

  @override
  State<AddExpenseScreen> createState() => _AddExpenseScreenState();
}

class _AddExpenseScreenState extends State<AddExpenseScreen> {
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _rate = TextEditingController();
  late String _currency = widget.ledger.trip.currency;
  DateTime? _rateDate;
  bool _rateLoading = false;
  bool _rateFailed = false;
  int _rateRequest = 0;
  late final Map<String, TextEditingController> _parts = {
    for (final m in widget.ledger.members) m.id: TextEditingController(),
  };
  late String _paidBy = (widget.ledger.me ?? widget.ledger.members.first).id;
  late final Set<String> _included = {for (final m in widget.ledger.members) m.id};
  ExpenseCategory _category = ExpenseCategory.other;
  bool _equal = true;
  bool _saving = false;
  bool _scanning = false;

  /// Zmienia się, gdy skan ustawi walutę: lista walut odświeża wtedy wybraną pozycję.
  int _currencyReset = 0;

  @override
  void initState() {
    super.initState();
    final e = widget.expense;
    if (e == null) return;
    final trip = widget.ledger.trip.currency;
    _title.text = e.title;
    _paidBy = e.paidBy;
    _category = e.category;
    _equal = e.equalSplit;
    final o = e.original;
    if (o != null) {
      _currency = o.currency;
      _amount.text = formatAmountInput(o.amountMinor, o.currency);
      _rate.text = formatRate(o.rate);
    } else {
      _amount.text = formatAmountInput(e.amountMinor, trip);
    }
    if (_equal) {
      _included
        ..clear()
        ..addAll(e.shares.keys);
    } else {
      for (final s in e.shares.entries) {
        _parts[s.key]?.text = formatAmountInput(s.value, trip);
      }
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _rate.dispose();
    for (final c in _parts.values) {
      c.dispose();
    }
    super.dispose();
  }

  String get _tripCurrency => widget.ledger.trip.currency;

  bool get _foreign => _currency != _tripCurrency;

  /// Kwota wpisana przez człowieka, w wybranej walucie.
  int? get _enteredMinor => parseAmount(_amount.text, _currency);

  /// Kwota w walucie wyjazdu (po przeliczeniu, gdy płacono w innej).
  int? get _amountMinor {
    final entered = _enteredMinor;
    if (entered == null || !_foreign) return entered;
    final rate = parseRate(_rate.text);
    if (rate == null) return null;
    return convertMinor(entered, from: _currency, to: _tripCurrency, rate: rate);
  }

  Future<void> _pickCurrency(String currency) async {
    setState(() {
      _currency = currency;
      _rate.clear();
      _rateDate = null;
      _rateFailed = false;
      _rateLoading = _foreign;
    });
    if (!_foreign) return;
    final request = ++_rateRequest;
    try {
      final quote = await widget.repository.fxRate(currency, _tripCurrency);
      if (!mounted || request != _rateRequest) return;
      setState(() {
        _rate.text = formatRate(quote.rate);
        _rateDate = quote.date;
        _rateLoading = false;
      });
    } catch (_) {
      if (!mounted || request != _rateRequest) return;
      setState(() {
        _rateLoading = false;
        _rateFailed = true;
      });
    }
  }

  /// Zdjęcie paragonu → AI wypełnia tytuł, kwotę, walutę i kategorię; człowiek sprawdza przed zapisem.
  Future<void> _scanReceipt() async {
    final l = L.of(context);
    final camera = await showModalBottomSheet<bool>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              key: const Key('scan-camera'),
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l.exScanCamera),
              onTap: () => Navigator.pop(context, true),
            ),
            ListTile(
              key: const Key('scan-gallery'),
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l.exScanGallery),
              onTap: () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    );
    if (camera == null || !mounted) return;
    final photo = await widget.pickReceipt(camera: camera);
    if (photo == null || !mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    if (!allowedPhotoTypes.contains(photo.mimeType)) {
      messenger.showSnackBar(SnackBar(content: Text(l.exScanError)));
      return;
    }
    setState(() => _scanning = true);
    try {
      final scan = await widget.repository.scanReceipt(photo.bytes, photo.mimeType, language: l.localeName);
      if (!mounted) return;
      final supported = scan.currency == _tripCurrency || currencies.contains(scan.currency);
      setState(() {
        _scanning = false;
        if (scan.title.isNotEmpty) _title.text = scan.title;
        _category = scan.category;
        if (supported) _amount.text = formatAmountInput(scan.amountMinor, scan.currency);
      });
      if (supported && scan.currency != _currency) {
        _currencyReset++;
        _pickCurrency(scan.currency);
      }
      messenger.showSnackBar(SnackBar(content: Text(supported ? l.exScanCheck : l.exScanCurrency(scan.currency))));
    } on ReceiptScanException catch (e) {
      if (!mounted) return;
      setState(() => _scanning = false);
      final text = switch (e.reason) {
        ReceiptScanFailure.notReceipt => l.exScanNotReceipt,
        ReceiptScanFailure.dailyLimit => l.exScanLimit,
        ReceiptScanFailure.failed => l.exScanError,
      };
      messenger.showSnackBar(SnackBar(content: Text(text)));
    }
  }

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
      final v = parseAmount(e.value.text, _tripCurrency);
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
    final original = _foreign
        ? ForeignAmount(amountMinor: _enteredMinor!, currency: _currency, rate: parseRate(_rate.text)!)
        : null;
    final tripId = widget.ledger.trip.id;
    try {
      final edited = widget.expense;
      if (edited == null) {
        await widget.repository.addExpense(
          tripId,
          title: _title.text,
          paidBy: _paidBy,
          amountMinor: _amountMinor!,
          shares: _shares!,
          category: _category,
          original: original,
        );
      } else {
        await widget.repository.updateExpense(
          tripId,
          edited.id,
          title: _title.text,
          paidBy: _paidBy,
          amountMinor: _amountMinor!,
          shares: _shares!,
          category: _category,
          original: original,
        );
      }
      if (mounted) Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.of(context).exSaveExpenseError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final l = L.of(context);
    final ledger = widget.ledger;
    void refresh(_) => setState(() {});
    return Scaffold(
      appBar: AppBar(title: Text(widget.expense == null ? l.exNewExpense : l.exEditExpense)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.m),
        children: [
          if (widget.expense == null) ...[
            OutlinedButton.icon(
              key: const Key('scan-receipt'),
              onPressed: _scanning || _saving ? null : _scanReceipt,
              icon: _scanning
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.receipt_long_outlined),
              label: Text(_scanning ? l.exScanning : l.exScanReceipt),
            ),
            const SizedBox(height: AppSpacing.m),
          ],
          TextField(
            controller: _title,
            maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: l.exWhat, hintText: l.exWhatHint),
            onChanged: refresh,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TextField(
                  key: const Key('expense-amount'),
                  controller: _amount,
                  keyboardType: TextInputType.numberWithOptions(decimal: currencyDecimals(_currency) > 0),
                  decoration: InputDecoration(labelText: l.exAmount),
                  onChanged: refresh,
                ),
              ),
              const SizedBox(width: AppSpacing.s),
              SizedBox(
                key: ValueKey(_currencyReset),
                width: 112,
                child: DropdownButtonFormField<String>(
                  key: const Key('expense-currency'),
                  initialValue: _currency,
                  isExpanded: true,
                  decoration: InputDecoration(labelText: l.exCurrency),
                  items: [
                    for (final c in {ledger.trip.currency, ...currencies})
                      DropdownMenuItem(value: c, child: Text(currencyUnit(c))),
                  ],
                  onChanged: (c) => c == null ? null : _pickCurrency(c),
                ),
              ),
            ],
          ),
          if (_foreign) ...[
            const SizedBox(height: AppSpacing.m),
            TextField(
              key: const Key('expense-rate'),
              controller: _rate,
              enabled: !_rateLoading,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: '1 $_currency =',
                suffixText: currencyUnit(_tripCurrency),
                helperText: _rateLoading
                    ? l.exRateLoading
                    : _rateFailed
                    ? l.exRateError
                    : _rateDate == null
                    ? null
                    : l.exRateSource(
                        DateFormat.MMMd(Localizations.localeOf(context).toLanguageTag()).format(_rateDate!),
                      ),
                helperMaxLines: 2,
              ),
              onChanged: refresh,
            ),
            if (_amountMinor != null) ...[
              const SizedBox(height: AppSpacing.s),
              Text(
                l.exConverted(ledger.format(_amountMinor!)),
                style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ],
          const SizedBox(height: AppSpacing.m),
          Wrap(
            spacing: AppSpacing.s,
            runSpacing: AppSpacing.xs,
            children: [
              for (final c in ExpenseCategory.values)
                ChoiceChip(
                  label: Text(categoryLabel(l, c)),
                  selected: c == _category,
                  showCheckmark: false,
                  onSelected: (_) => setState(() => _category = c),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.m),
          DropdownButtonFormField<String>(
            initialValue: _paidBy,
            decoration: InputDecoration(labelText: l.exWhoPaid),
            items: [for (final m in ledger.members) DropdownMenuItem(value: m.id, child: Text(memberName(l, m)))],
            onChanged: (v) => setState(() => _paidBy = v ?? _paidBy),
          ),
          const SizedBox(height: AppSpacing.m),
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: true, label: Text(l.exEqual)),
              ButtonSegment(value: false, label: Text(l.exParts)),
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
                title: Text(memberName(l, m)),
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
                  decoration: InputDecoration(labelText: memberName(l, m), suffixText: currencyUnit(_tripCurrency)),
                  onChanged: refresh,
                ),
              ),
            Text(
              _remaining == 0
                  ? l.exAllSplit
                  : _remaining > 0
                  ? l.exLeftToSplit(ledger.format(_remaining))
                  : l.exTooMuch(ledger.format(-_remaining)),
              style: t.bodySmall?.copyWith(
                color: _remaining == 0 ? Theme.of(context).colorScheme.secondary : Theme.of(context).colorScheme.error,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.l),
          FilledButton(
            onPressed: _saving || !_valid ? null : _save,
            child: Text(widget.expense == null ? l.exSaveExpense : l.exSaveChanges),
          ),
        ],
      ),
    );
  }
}
