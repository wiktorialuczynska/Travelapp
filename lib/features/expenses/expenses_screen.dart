import 'package:flutter/material.dart';

import '../../data/expenses.dart';
import '../../data/expenses_repository.dart';
import '../../theme/app_tokens.dart';
import 'trip_screen.dart';

/// Zakładka Wydatki: lista wspólnych wyjazdów do rozliczenia.
class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key, required this.repository});

  final ExpensesRepository repository;

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  late Future<List<Trip>> _trips = widget.repository.trips();

  void _reload() {
    setState(() {
      _trips = widget.repository.trips();
    });
  }

  Future<void> _open(Trip trip) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TripScreen(repository: widget.repository, tripId: trip.id),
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
                const Text('Nie udało się wczytać wyjazdów.'),
                TextButton(onPressed: _reload, child: const Text('Spróbuj ponownie')),
              ],
            ),
          );
        }
        final trips = snap.data!;
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.m),
          children: [
            Text('Wydatki', style: t.headlineMedium),
            const SizedBox(height: AppSpacing.xs),
            Text('Wspólne wyjazdy i kto komu ile oddaje.', style: t.bodySmall),
            const SizedBox(height: AppSpacing.m),
            if (trips.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.l),
                child: Text('Nie masz jeszcze wyjazdów do rozliczenia.', style: t.bodyMedium),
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
            FilledButton.icon(onPressed: _create, icon: const Icon(Icons.add), label: const Text('Nowy wyjazd')),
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
      final trip = await widget.repository.createTrip(_name.text, guests);
      if (mounted) Navigator.of(context).pop(trip);
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nie udało się zapisać wyjazdu.')));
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
          Text('Nowy wyjazd', style: t.titleLarge),
          const SizedBox(height: AppSpacing.m),
          TextField(
            controller: _name,
            autofocus: true,
            maxLength: 80,
            textCapitalization: TextCapitalization.sentences,
            decoration: const InputDecoration(labelText: 'Nazwa', hintText: 'np. Lizbona, maj'),
            onChanged: (_) => setState(() {}),
          ),
          TextField(
            controller: _guests,
            textCapitalization: TextCapitalization.words,
            decoration: const InputDecoration(
              labelText: 'Kto jedzie z Tobą?',
              hintText: 'Imiona po przecinku, np. Ola, Kuba',
            ),
          ),
          const SizedBox(height: AppSpacing.m),
          FilledButton(
            onPressed: _saving || _name.text.trim().isEmpty ? null : _save,
            child: const Text('Utwórz wyjazd'),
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
