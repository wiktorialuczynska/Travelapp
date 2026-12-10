import 'package:flutter/material.dart';

import '../../data/expenses.dart';
import '../../data/expenses_repository.dart';
import '../../data/location.dart';
import '../../data/locator.dart';
import '../../data/money.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_tokens.dart';
import 'trip_screen.dart';

/// Zakładka Wydatki: lista wspólnych wyjazdów do rozliczenia.
class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key, required this.repository, this.location, this.locator});

  final ExpensesRepository repository;

  /// Udostępnianie lokalizacji na wyjazdach; null = ukryte.
  final LocationRepository? location;
  final Locator? locator;

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  late Future<List<Trip>> _trips = widget.repository.trips();
  List<TripInvite> _invites = const [];
  bool _answering = false;

  @override
  void initState() {
    super.initState();
    _loadInvites();
  }

  Future<void> _loadInvites() async {
    try {
      final list = await widget.repository.invites();
      if (mounted) setState(() => _invites = list);
    } catch (_) {
      // Bez zaproszeń lista wyjazdów i tak działa.
    }
  }

  void _reload() {
    setState(() {
      _trips = widget.repository.trips();
    });
    _loadInvites();
  }

  Future<void> _answer(TripInvite invite, bool accept) async {
    setState(() => _answering = true);
    try {
      await widget.repository.answerInvite(invite.memberId, accept: accept);
      _reload();
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.of(context).errGeneric)));
    } finally {
      if (mounted) setState(() => _answering = false);
    }
  }

  Future<void> _open(Trip trip) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TripScreen(
          repository: widget.repository,
          tripId: trip.id,
          location: widget.location,
          locator: widget.locator,
        ),
      ),
    );
    _reload();
  }

  Future<void> _create() async {
    final trip = await showModalBottomSheet<Trip>(
      context: context,
      isScrollControlled: true,
      builder: (_) => NewTripSheet(repository: widget.repository),
    );
    if (trip == null) return;
    _reload();
    await _open(trip);
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return FutureBuilder<List<Trip>>(
      future: _trips,
      builder: (context, snap) {
        if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
        if (snap.hasError) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(L.of(context).exLoadTripsError),
                TextButton(onPressed: _reload, child: Text(L.of(context).retry)),
              ],
            ),
          );
        }
        final trips = snap.data!;
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.m),
          children: [
            Text(L.of(context).exTitle, style: t.headlineMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(L.of(context).exIntro, style: t.bodySmall),
            const SizedBox(height: AppSpacing.m),
            for (final invite in _invites) ...[
              InviteCard(invite: invite, busy: _answering, onAnswer: (accept) => _answer(invite, accept)),
              const SizedBox(height: AppSpacing.s),
            ],
            if (trips.isEmpty && _invites.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.l),
                child: Text(L.of(context).exNoTrips, style: t.bodyMedium),
              ),
            for (final trip in trips)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.luggage_outlined),
                  title: Text(trip.name, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _open(trip),
                ),
              ),
            const SizedBox(height: AppSpacing.m),
            FilledButton.icon(onPressed: _create, icon: const Icon(Icons.add), label: Text(L.of(context).exNewTrip)),
          ],
        );
      },
    );
  }
}

/// Formularz nowego wyjazdu: nazwa i imiona współtowarzyszy.
class NewTripSheet extends StatefulWidget {
  const NewTripSheet({super.key, required this.repository});

  final ExpensesRepository repository;

  @override
  State<NewTripSheet> createState() => _NewTripSheetState();
}

class _NewTripSheetState extends State<NewTripSheet> {
  final _name = TextEditingController();
  final _guests = TextEditingController();
  String _currency = 'PLN';
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _guests.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      final guests = parseNames(_guests.text);
      final trip = await widget.repository.createTrip(_name.text, guests, currency: _currency);
      if (mounted) Navigator.of(context).pop(trip);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.of(context).exSaveTripError)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.m,
        AppSpacing.m,
        AppSpacing.m,
        AppSpacing.m + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(L.of(context).exNewTrip, style: t.titleLarge),
          const SizedBox(height: AppSpacing.m),
          TextField(
            controller: _name,
            autofocus: true,
            maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            decoration: InputDecoration(labelText: L.of(context).exTripName, hintText: L.of(context).exTripNameHint),
            onChanged: (_) => setState(() {}),
          ),
          TextField(
            controller: _guests,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: L.of(context).exWhoGoes, hintText: L.of(context).exWhoGoesHint),
          ),
          const SizedBox(height: AppSpacing.m),
          DropdownButtonFormField<String>(
            key: const Key('trip-currency'),
            initialValue: _currency,
            decoration: InputDecoration(
              labelText: L.of(context).exTripCurrency,
              helperText: L.of(context).exTripCurrencyHint,
            ),
            items: [for (final c in currencies) DropdownMenuItem(value: c, child: Text(c))],
            onChanged: (c) => setState(() => _currency = c ?? _currency),
          ),
          const SizedBox(height: AppSpacing.m),
          FilledButton(
            onPressed: _saving || _name.text.trim().isEmpty ? null : _save,
            child: Text(L.of(context).exCreateTrip),
          ),
        ],
      ),
    );
  }
}

/// „Ola, Kuba ,, Ania” → [Ola, Kuba, Ania]; bez pustych i powtórek, najwyżej 40 znaków.
List<String> parseNames(String text) {
  final seen = <String>{};
  return [
    for (final raw in text.split(RegExp(r'[,;\n]')))
      if (raw.trim().isNotEmpty && seen.add(raw.trim().toLowerCase()))
        raw.trim().length > 40 ? raw.trim().substring(0, 40) : raw.trim(),
  ];
}

/// Zaproszenie na wyjazd z przyciskami „Dołącz” i „Odrzuć”.
class InviteCard extends StatelessWidget {
  const InviteCard({super.key, required this.invite, required this.onAnswer, this.busy = false});

  final TripInvite invite;
  final ValueChanged<bool> onAnswer;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    final who = invite.invitedBy;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.m),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              who == null || who.isEmpty ? l.invCard(invite.tripName) : l.invCardFrom(who, invite.tripName),
              style: t.titleMedium,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(l.invCardNick(invite.nickname), style: t.bodySmall),
            const SizedBox(height: AppSpacing.s),
            Wrap(
              spacing: AppSpacing.s,
              children: [
                FilledButton(onPressed: busy ? null : () => onAnswer(true), child: Text(l.invJoin)),
                TextButton(onPressed: busy ? null : () => onAnswer(false), child: Text(l.invDecline)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
