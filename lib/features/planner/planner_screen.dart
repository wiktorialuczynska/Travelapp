import 'package:flutter/material.dart';

import '../../data/planner_repository.dart';
import '../../data/trip_plan.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_tokens.dart';
import '../../widgets/tag.dart';

/// Planer AI: prośba o plan → plan dzień po dniu → „popraw plan”.
class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key, required this.repository});

  final PlannerRepository repository;

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen> {
  PlanVersion? _current;
  bool _loading = true;
  bool _working = false;
  bool _showForm = false;
  int _day = 0;

  final _destination = TextEditingController();
  final _notes = TextEditingController();
  final _feedback = TextEditingController();
  int _days = 3;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _destination.dispose();
    _notes.dispose();
    _feedback.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    PlanVersion? latest;
    try {
      latest = await widget.repository.latest();
    } catch (_) {
      // Bez planu pokażemy formularz.
    }
    if (!mounted) return;
    setState(() {
      _current = latest;
      _loading = false;
    });
  }

  Future<void> _run(Future<PlanVersion> Function() action) async {
    FocusScope.of(context).unfocus();
    setState(() => _working = true);
    try {
      final result = await action();
      if (!mounted) return;
      setState(() {
        _current = result;
        _showForm = false;
        _day = 0;
        _feedback.clear();
      });
    } on PlannerException catch (e) {
      if (mounted)
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(plannerErrorText(L.of(context), e.code))));
    } finally {
      if (mounted) setState(() => _working = false);
    }
  }

  void _create() {
    if (_destination.text.trim().isEmpty) return;
    _run(
      () => widget.repository.create(
        TripRequest(
          destination: _destination.text,
          days: _days,
          notes: _notes.text,
          language: Localizations.localeOf(context).languageCode,
        ),
      ),
    );
  }

  void _refine() {
    final current = _current;
    if (current == null || _feedback.text.trim().isEmpty) return;
    _run(() => widget.repository.refine(current.planId, _feedback.text));
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    if (_working) return const _Working();
    final current = _current;
    if (current == null || _showForm) return _buildForm(context, canCancel: current != null);
    return _buildPlan(context, current);
  }

  Widget _buildForm(BuildContext context, {required bool canCancel}) {
    final t = Theme.of(context).textTheme;
    final l = L.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.m),
      children: [
        Text(l.plNewPlan, style: t.headlineMedium),
        const SizedBox(height: AppSpacing.xs),
        Text(l.plIntro, style: t.bodySmall),
        const SizedBox(height: AppSpacing.m),
        TextField(
          controller: _destination,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(labelText: l.plDestination, hintText: l.plDestinationHint),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.m),
        Row(
          children: [
            Expanded(child: Text(l.plDays, style: t.bodyMedium)),
            IconButton(
              tooltip: l.plFewerDays,
              onPressed: _days > 1 ? () => setState(() => _days--) : null,
              icon: const Icon(Icons.remove_circle_outline),
            ),
            Text('$_days', style: t.titleMedium),
            IconButton(
              tooltip: l.plMoreDays,
              onPressed: _days < 14 ? () => setState(() => _days++) : null,
              icon: const Icon(Icons.add_circle_outline),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.s),
        TextField(
          controller: _notes,
          maxLength: 500,
          maxLines: 3,
          minLines: 1,
          decoration: InputDecoration(labelText: l.plNotes, hintText: l.plNotesHint),
        ),
        const SizedBox(height: AppSpacing.m),
        FilledButton(onPressed: _destination.text.trim().isEmpty ? null : _create, child: Text(l.plCreate)),
        if (canCancel) TextButton(onPressed: () => setState(() => _showForm = false), child: Text(l.plBackToPlan)),
      ],
    );
  }

  Widget _buildPlan(BuildContext context, PlanVersion current) {
    final t = Theme.of(context).textTheme;
    final l = L.of(context);
    final plan = current.plan;
    final day = _day < plan.days.length ? _day : 0;
    final stops = plan.days.isEmpty ? const <PlanStop>[] : plan.days[day].stops;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.m),
      children: [
        Text(l.plVersion(current.version), style: t.bodySmall),
        Text(l.plTitle(plan.title, l.plDaysCount(plan.days.length)), style: t.headlineMedium),
        const SizedBox(height: AppSpacing.s),
        Wrap(
          spacing: AppSpacing.s,
          children: [Tag(l.plCostPerPerson(formatPln(plan.totalCostPln)), color: AppColors.accent)],
        ),
        if (plan.summary.isNotEmpty) ...[const SizedBox(height: AppSpacing.s), Text(plan.summary, style: t.bodyMedium)],
        const SizedBox(height: AppSpacing.m),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var i = 0; i < plan.days.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.s),
                  child: ChoiceChip(
                    label: Text(l.plDay(i + 1)),
                    selected: i == day,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _day = i),
                  ),
                ),
            ],
          ),
        ),
        if (plan.days.isNotEmpty && plan.days[day].theme.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.s),
          Text(plan.days[day].theme, style: t.titleMedium),
        ],
        const SizedBox(height: AppSpacing.xs),
        for (final s in stops) _StopRow(stop: s),
        if (plan.tips.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.m),
          Text(l.plTips, style: t.titleMedium),
          for (final tip in plan.tips)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text('• $tip', style: t.bodySmall),
            ),
        ],
        const SizedBox(height: AppSpacing.s),
        Text(l.plCheckHours, style: t.bodySmall?.copyWith(color: AppColors.muted)),
        const SizedBox(height: AppSpacing.m),
        TextField(
          controller: _feedback,
          maxLength: 1000,
          minLines: 1,
          maxLines: 4,
          decoration: InputDecoration(hintText: l.plFeedbackHint),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: AppSpacing.s),
        FilledButton(onPressed: _feedback.text.trim().isEmpty ? null : _refine, child: Text(l.plRefine)),
        TextButton(onPressed: () => setState(() => _showForm = true), child: Text(l.plNewPlan)),
      ],
    );
  }
}

class _StopRow extends StatelessWidget {
  const _StopRow({required this.stop});

  final PlanStop stop;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final l = L.of(context);
    final details = stopDetails(stop, l);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.s),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 52,
            child: Text(
              stop.time,
              style: t.titleSmall?.copyWith(color: AppColors.primary, fontWeight: FontWeight.w700),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(stop.name, style: t.bodyMedium?.copyWith(fontWeight: FontWeight.w600)),
                    if (stop.hiddenGem) Tag(l.hiddenGem, color: AppColors.accent),
                  ],
                ),
                if (details.isNotEmpty) ...[const SizedBox(height: 2), Text(details, style: t.bodySmall)],
                if (stop.description.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(stop.description, style: t.bodySmall),
                ],
                if (stop.funFact.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    l.plFunFact(stop.funFact),
                    style: t.bodySmall?.copyWith(fontStyle: FontStyle.italic, color: AppColors.muted),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Working extends StatelessWidget {
  const _Working();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: AppSpacing.m),
          Text(L.of(context).plWorking, style: Theme.of(context).textTheme.bodyMedium),
          Text(L.of(context).plWorkingHint, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Komunikat błędu planera w języku aplikacji.
String plannerErrorText(L l, String code) => switch (code) {
  'daily_limit' => l.plErrDailyLimit,
  'not_configured' => l.plErrNotConfigured,
  'busy' => l.plErrBusy,
  'refused' => l.plErrRefused,
  'unauthorized' => l.plErrUnauthorized,
  'bad_request' => l.plErrBadRequest,
  'offline' => l.plErrOffline,
  _ => l.errGeneric,
};

/// Kwota w złotych bez groszy, z odstępem tysięcy: „1 180 zł”.
String formatPln(num value) {
  final digits = value.round().toString();
  final buf = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buf.write(' ');
    buf.write(digits[i]);
  }
  return '$buf zł';
}

/// Linia szczegółów punktu: godziny · koszt · dojazd.
String stopDetails(PlanStop s, L l) => [
  if (s.openingHours.isNotEmpty) l.plOpen(s.openingHours),
  s.costPln == 0 ? '0 zł' : formatPln(s.costPln),
  if (s.transport.isNotEmpty) s.transport,
].join(' · ');
