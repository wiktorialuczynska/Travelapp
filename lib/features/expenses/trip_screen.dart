import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../config/links.dart';

import '../../data/expenses.dart';
import '../../data/expenses_repository.dart';
import '../../data/location.dart';
import '../../data/locator.dart';
import '../../data/money.dart';
import '../../l10n/app_localizations.dart';
import 'labels.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/avatar.dart';
import 'add_expense_screen.dart';
import '../location/trip_location_screen.dart';

/// Jeden wyjazd: saldo, przelewy do zrobienia i lista wydatków.
class TripScreen extends StatefulWidget {
  const TripScreen({super.key, required this.repository, required this.tripId, this.location, this.locator});

  final ExpensesRepository repository;
  final String tripId;

  /// Udostępnianie lokalizacji; null = funkcja ukryta (np. w testach rozliczeń).
  final LocationRepository? location;
  final Locator? locator;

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

  Future<void> _addExpense(TripLedger ledger, [Expense? expense]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => AddExpenseScreen(repository: widget.repository, ledger: ledger, expense: expense),
      ),
    );
    if (saved == true) await _load();
  }

  Future<void> _editBudget(TripLedger ledger) async {
    final result = await showDialog<({int? budget})>(
      context: context,
      builder: (_) => BudgetDialog(trip: ledger.trip),
    );
    if (result == null || !mounted) return;
    await _guard(() => widget.repository.setBudget(ledger.trip.id, result.budget), L.of(context).budError);
  }

  Future<void> _settle(TripLedger ledger, Transfer t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(L.of(context).trMarkPaid),
        content: Text(
          '${memberName(L.of(context), ledger.member(t.from))} → ${memberName(L.of(context), ledger.member(t.to))}: ${ledger.format(t.amountMinor)}',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(L.of(context).dialogCancel)),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(L.of(context).trPaid)),
        ],
      ),
    );
    if (ok == true) await _guard(() => widget.repository.addSettlement(ledger.trip.id, t), L.of(context).errSave);
  }

  Future<void> _addMember(TripLedger ledger) async {
    final l = L.of(context);
    final result = await showDialog<({String name, String email})>(
      context: context,
      builder: (_) => const AddMemberDialog(),
    );
    if (result == null || !mounted) return;
    if (result.email.isEmpty) {
      await _guard(() => widget.repository.addMember(ledger.trip.id, result.name), l.trAddPersonError);
      return;
    }
    try {
      final memberId = await widget.repository.inviteMember(ledger.trip.id, email: result.email, nickname: result.name);
      await _load();
      if (!mounted) return;
      await _sendInvite(ledger.trip, memberId, nickname: result.name.trim(), email: result.email.trim().toLowerCase());
      return;
    } on StateError {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.invAlready)));
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.trAddPersonError)));
    }
    await _load();
  }

  void _toast(String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  /// Wysyła maila z zaproszeniem; gdy się nie da, pokazuje zaproszenie do skopiowania.
  Future<void> _sendInvite(Trip trip, String memberId, {required String nickname, required String email}) async {
    final l = L.of(context);
    // Mail z zaproszeniem jest w języku aplikacji osoby zapraszającej (7 języków).
    final language = Localizations.localeOf(context).languageCode;
    final result = await widget.repository.sendInvite(trip.id, memberId, language: language);
    if (!mounted) return;
    switch (result) {
      case InviteDelivery.sent:
        _toast(l.invMailed(email));
      case InviteDelivery.tooSoon:
        _toast(l.invTooSoon);
      case InviteDelivery.notConfigured || InviteDelivery.failed:
        await showDialog<void>(
          context: context,
          builder: (_) => InviteShareDialog(trip: trip, nickname: nickname, email: email),
        );
    }
  }

  /// Opcje dla osoby, która jeszcze nie dołączyła: ponowny mail albo zaproszenie do skopiowania.
  Future<void> _invitedOptions(TripLedger ledger, Member m) async {
    final l = L.of(context);
    final choice = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(title: Text(l.invOptionsTitle(m.name)), subtitle: Text(m.invitedEmail ?? '')),
            ListTile(
              leading: const Icon(Icons.mail_outline),
              title: Text(l.invResend),
              onTap: () => Navigator.pop(context, 'resend'),
            ),
            ListTile(
              leading: const Icon(Icons.copy),
              title: Text(l.invCopy),
              onTap: () => Navigator.pop(context, 'copy'),
            ),
          ],
        ),
      ),
    );
    if (!mounted || choice == null) return;
    final email = m.invitedEmail ?? '';
    if (choice == 'resend') {
      await _sendInvite(ledger.trip, m.id, nickname: m.name, email: email);
    } else {
      await Clipboard.setData(ClipboardData(text: inviteShareText(l, ledger.trip, m.name, email)));
      if (mounted) _toast(l.invCopied);
    }
  }

  Future<void> _delete(TripLedger ledger, Expense e) =>
      _guard(() => widget.repository.deleteExpense(ledger.trip.id, e.id), L.of(context).trDeleteError);

  @override
  Widget build(BuildContext context) {
    final ledger = _ledger;
    return Scaffold(
      appBar: AppBar(
        title: Text(ledger?.trip.name ?? ''),
        actions: [
          if (ledger != null)
            IconButton(
              tooltip: L.of(context).trAddPerson,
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
              label: Text(L.of(context).trAddExpense),
            ),
      body: ledger == null
          ? Center(
              child: _error == null
                  ? const CircularProgressIndicator()
                  : TextButton(onPressed: _load, child: Text(L.of(context).trLoadError)),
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
        Text(L.of(context).trSummary(ledger.members.length, ledger.format(ledger.totalMinor)), style: t.bodySmall),
        const SizedBox(height: AppSpacing.s),
        MembersRow(members: ledger.members, onInvitedTap: (m) => _invitedOptions(ledger, m)),
        const SizedBox(height: AppSpacing.s),
        if (widget.location case final location? when ledger.me != null) ...[
          OutlinedButton.icon(
            key: const Key('trip-location'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => TripLocationScreen(
                  repository: location,
                  locator: widget.locator ?? const DeviceLocator(),
                  ledger: ledger,
                ),
              ),
            ),
            icon: const Icon(Icons.near_me_outlined),
            label: Text(L.of(context).locOpen),
          ),
          const SizedBox(height: AppSpacing.s),
        ],
        BalanceCard(ledger: ledger),
        const SizedBox(height: AppSpacing.s),
        BudgetCard(ledger: ledger, onEdit: () => _editBudget(ledger)),
        if (transfers.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.m),
          Text(L.of(context).trToPay, style: t.titleMedium),
          for (final tr in transfers)
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                '${memberName(L.of(context), ledger.member(tr.from))} → ${memberName(L.of(context), ledger.member(tr.to))}',
              ),
              subtitle: Text(ledger.format(tr.amountMinor)),
              trailing: OutlinedButton(onPressed: () => _settle(ledger, tr), child: Text(L.of(context).trPaid)),
            ),
        ],
        const SizedBox(height: AppSpacing.m),
        Text(L.of(context).trExpenses, style: t.titleMedium),
        if (ledger.expenses.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.m),
            child: Text(L.of(context).trNoExpenses, style: t.bodySmall),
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
                title: Text(L.of(context).trDeleteQ(e.title)),
                actions: [
                  TextButton(onPressed: () => Navigator.pop(context, false), child: Text(L.of(context).dialogCancel)),
                  FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(L.of(context).trDelete)),
                ],
              ),
            ),
            onDismissed: (_) => _delete(ledger, e),
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              onTap: () => _addExpense(ledger, e),
              title: Text(e.title, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
              subtitle: Text(
                L
                    .of(context)
                    .trPaidBy(
                      memberName(L.of(context), ledger.member(e.paidBy)),
                      e.equalSplit ? L.of(context).trEqualShort : L.of(context).trPartsShort,
                    ),
                style: t.bodySmall,
              ),
              trailing: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(ledger.format(e.amountMinor), style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w700)),
                  if (e.original case final o?) Text(formatMinor(o.amountMinor, o.currency), style: t.bodySmall),
                ],
              ),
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
    final l = L.of(context);
    final (label, amount) = switch (balance) {
      > 0 => (l.trYouGet, ledger.format(balance)),
      < 0 => (l.trYouOwe, ledger.format(-balance)),
      _ => (l.trBalance, l.trSettled),
    };
    return Container(
      padding: const EdgeInsets.all(AppSpacing.m),
      decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(AppRadius.card)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white)),
          Text(amount, style: t.headlineMedium?.copyWith(color: Colors.white)),
        ],
      ),
    );
  }
}

/// Uczestnicy wyjazdu: zdjęcia albo inicjały, zaproszeni z dopiskiem.
class MembersRow extends StatelessWidget {
  const MembersRow({super.key, required this.members, this.onInvitedTap});

  final List<Member> members;

  /// Stuknięcie w osobę, która jeszcze nie dołączyła.
  final ValueChanged<Member>? onInvitedTap;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final m in members)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.m),
              child: InkWell(
                key: ValueKey('member-${m.id}'),
                borderRadius: BorderRadius.circular(AppRadius.field),
                onTap: m.isInvited && onInvitedTap != null ? () => onInvitedTap!(m) : null,
                child: SizedBox(
                  width: 64,
                  child: Column(
                    children: [
                      Opacity(
                        opacity: m.isInvited ? 0.5 : 1,
                        child: Avatar(url: m.avatarUrl, name: memberName(l, m), radius: 22),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        memberName(l, m),
                        style: t.bodySmall?.copyWith(color: t.bodyMedium?.color),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      if (m.isInvited)
                        Text(
                          l.invPending,
                          style: t.bodySmall?.copyWith(fontSize: 11.5),
                          maxLines: 2,
                          textAlign: TextAlign.center,
                        ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Dodanie osoby: nick i (opcjonalnie) e-mail do zaproszenia.
class AddMemberDialog extends StatefulWidget {
  const AddMemberDialog({super.key});

  @override
  State<AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends State<AddMemberDialog> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  String? _nameError;
  String? _emailError;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    super.dispose();
  }

  void _ok(L l) {
    final name = _name.text.trim();
    final email = _email.text.trim();
    setState(() {
      _nameError = name.isEmpty || name.length > 40 ? l.errNickname : null;
      _emailError = email.isNotEmpty && !isValidEmail(email) ? l.errEmail : null;
    });
    if (_nameError == null && _emailError == null) Navigator.pop(context, (name: name, email: email));
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    return AlertDialog(
      title: Text(l.trAddPerson),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            key: const Key('member-name'),
            controller: _name,
            autofocus: true,
            maxLength: 40,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l.nicknameLabel, errorText: _nameError),
          ),
          TextField(
            key: const Key('member-email'),
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: l.invEmailOptional,
              helperText: l.invEmailHelp,
              helperMaxLines: 3,
              errorText: _emailError,
            ),
            onSubmitted: (_) => _ok(l),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.dialogCancel)),
        FilledButton(onPressed: () => _ok(l), child: Text(l.trAdd)),
      ],
    );
  }
}

/// Budżet wyjazdu: ile wydano z budżetu, pasek i ile zostało. Bez budżetu przycisk „Ustaw budżet”.
class BudgetCard extends StatelessWidget {
  const BudgetCard({super.key, required this.ledger, required this.onEdit});

  final TripLedger ledger;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    final budget = ledger.trip.budgetMinor;
    if (budget == null) {
      return Align(
        alignment: Alignment.centerLeft,
        child: TextButton.icon(
          key: const Key('budget-set'),
          onPressed: onEdit,
          icon: const Icon(Icons.savings_outlined),
          label: Text(l.budSet),
        ),
      );
    }
    final spent = ledger.totalMinor;
    final left = budget - spent;
    final over = left < 0;
    final scheme = Theme.of(context).colorScheme;
    final color = over ? scheme.error : scheme.secondary;
    return Card(
      child: InkWell(
        key: const Key('budget-card'),
        borderRadius: BorderRadius.circular(AppRadius.card),
        onTap: onEdit,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.m),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(child: Text(l.budTitle, style: t.titleMedium)),
                  Text(
                    over ? l.budOver(ledger.format(-left)) : l.budLeft(ledger.format(left)),
                    style: t.bodyMedium?.copyWith(color: color, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.s),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.button),
                child: LinearProgressIndicator(
                  value: (spent / budget).clamp(0.0, 1.0),
                  minHeight: 10,
                  color: color,
                  backgroundColor: AppColors.line,
                ),
              ),
              const SizedBox(height: AppSpacing.s),
              Text(l.budSpent(ledger.format(spent), ledger.format(budget)), style: t.bodySmall),
            ],
          ),
        ),
      ),
    );
  }
}

/// Okno ustawiania budżetu. Zwraca nowy budżet (null = usuń) albo null, gdy anulowano.
class BudgetDialog extends StatefulWidget {
  const BudgetDialog({super.key, required this.trip});

  final Trip trip;

  @override
  State<BudgetDialog> createState() => _BudgetDialogState();
}

class _BudgetDialogState extends State<BudgetDialog> {
  late final _amount = TextEditingController(
    text: widget.trip.budgetMinor == null ? '' : formatAmountInput(widget.trip.budgetMinor!, widget.trip.currency),
  );

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  int? get _value => parseAmount(_amount.text, widget.trip.currency);

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final value = _value;
    return AlertDialog(
      title: Text(l.budTitle),
      content: TextField(
        key: const Key('budget-amount'),
        controller: _amount,
        autofocus: true,
        keyboardType: TextInputType.numberWithOptions(decimal: currencyDecimals(widget.trip.currency) > 0),
        decoration: InputDecoration(helperText: l.budHint, suffixText: currencyUnit(widget.trip.currency)),
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        if (widget.trip.budgetMinor != null)
          TextButton(onPressed: () => Navigator.pop(context, (budget: null)), child: Text(l.budRemove)),
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.dialogCancel)),
        FilledButton(
          onPressed: value == null || value <= 0 ? null : () => Navigator.pop(context, (budget: value)),
          child: Text(l.budSave),
        ),
      ],
    );
  }
}

/// Tekst zaproszenia do wysłania samemu (SMS, komunikator).
String inviteShareText(L l, Trip trip, String nickname, String email) =>
    l.invShareText(trip.name, nickname, email, appUrl);

/// Okno z zaproszeniem do skopiowania, gdy mail nie wyszedł automatycznie.
class InviteShareDialog extends StatelessWidget {
  const InviteShareDialog({super.key, required this.trip, required this.nickname, required this.email});

  final Trip trip;
  final String nickname;
  final String email;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final text = inviteShareText(l, trip, nickname, email);
    return AlertDialog(
      title: Text(l.invShareTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.invShareBody(email)),
          const SizedBox(height: AppSpacing.m),
          Container(
            padding: const EdgeInsets.all(AppSpacing.s),
            decoration: BoxDecoration(color: AppColors.line, borderRadius: BorderRadius.circular(AppRadius.field)),
            child: SelectableText(text),
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.close)),
        FilledButton.icon(
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: text));
            if (!context.mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.invCopied)));
            Navigator.pop(context);
          },
          icon: const Icon(Icons.copy),
          label: Text(l.invCopy),
        ),
      ],
    );
  }
}
