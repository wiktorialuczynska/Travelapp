import 'package:flutter/material.dart';

import '../../data/expenses.dart';
import '../../data/expenses_repository.dart';
import '../../data/location.dart';
import '../../data/locator.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_tokens.dart';
import 'trip_location_screen.dart';

/// „Gdzie jesteśmy” z menu bocznego: lista wyjazdów, po wybraniu mapa współtowarzyszy.
class LocationTripsScreen extends StatefulWidget {
  const LocationTripsScreen({
    super.key,
    required this.expenses,
    required this.repository,
    required this.locator,
    this.showTiles = true,
  });

  final ExpensesRepository expenses;
  final LocationRepository repository;
  final Locator locator;

  /// Kafelki mapy z sieci (w testach wyłączone).
  final bool showTiles;

  @override
  State<LocationTripsScreen> createState() => _LocationTripsScreenState();
}

class _LocationTripsScreenState extends State<LocationTripsScreen> {
  late Future<List<Trip>> _trips = widget.expenses.trips();
  String? _opening;

  Future<void> _open(Trip trip) async {
    if (_opening != null) return;
    setState(() => _opening = trip.id);
    try {
      final ledger = await widget.expenses.ledger(trip.id);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => TripLocationScreen(
            repository: widget.repository,
            locator: widget.locator,
            ledger: ledger,
            showTiles: widget.showTiles,
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(L.of(context).trLoadError)));
      }
    } finally {
      if (mounted) setState(() => _opening = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final t = Theme.of(context).textTheme;
    return FutureBuilder<List<Trip>>(
      future: _trips,
      builder: (context, snap) {
        final trips = snap.data;
        return ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.m, AppSpacing.l, AppSpacing.m, AppSpacing.xl),
          children: [
            Text(l.locTitle, style: t.headlineMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(l.locPickTrip, style: t.bodyMedium),
            const SizedBox(height: AppSpacing.m),
            if (snap.hasError)
              Column(
                children: [
                  Text(l.exLoadTripsError),
                  TextButton(onPressed: () => setState(() => _trips = widget.expenses.trips()), child: Text(l.retry)),
                ],
              )
            else if (trips == null)
              const Center(
                child: Padding(padding: EdgeInsets.all(AppSpacing.xl), child: CircularProgressIndicator()),
              )
            else if (trips.isEmpty)
              Text(l.locNoTrips, key: const Key('location-no-trips'))
            else
              for (final trip in trips)
                Card(
                  child: ListTile(
                    key: Key('location-trip-${trip.id}'),
                    leading: const Icon(Icons.near_me_outlined),
                    title: Text(trip.name),
                    trailing: _opening == trip.id
                        ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : const Icon(Icons.chevron_right),
                    onTap: () => _open(trip),
                  ),
                ),
          ],
        );
      },
    );
  }
}
