import 'package:flutter/material.dart';

import '../medication/models/medicine.dart';
import '../medication/services/medication_store.dart';
import '../../shared/widgets/medication_status_chip.dart';
import '../../shared/widgets/section_heading.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({required this.store, super.key});

  final MedicationStore store;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final now = DateTime.now();
        final today = DateTime(now.year, now.month, now.day);
        final entries = [
          for (final medicine in store.medicines)
            if (medicine.isVerified && medicine.isActiveOn(today))
              for (final time in medicine.times) (medicine: medicine, time: time),
        ]..sort((a, b) => a.time.compareTo(b.time));
        final takenCount = entries.where((entry) =>
            store.recordFor(entry.medicine.id, today, entry.time)?.action == DoseAction.taken).length;
        final remaining = entries.length - takenCount;
        final colors = Theme.of(context).colorScheme;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Today', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(_dateLabel(now), style: TextStyle(color: colors.onSurfaceVariant)),
                    ],
                  ),
                ),
                CircleAvatar(backgroundColor: colors.primaryContainer, foregroundColor: colors.primary, child: const Icon(Icons.favorite_outline_rounded)),
              ],
            ),
            const SizedBox(height: 22),
            _DailySummaryCard(total: entries.length, taken: takenCount),
            const SizedBox(height: 26),
            SectionHeading(title: "Today's schedule", action: Text('${entries.length} doses', style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12))),
            const SizedBox(height: 12),
            if (entries.isEmpty)
              const _EmptyScheduleCard()
            else
              for (final entry in entries) ...[
                _DoseCard(
                  medicine: entry.medicine,
                  time: entry.time,
                  store: store,
                  date: today,
                ),
                const SizedBox(height: 10),
              ],
            const SizedBox(height: 18),
            _SafetyNote(color: colors),
            if (entries.isNotEmpty && remaining == 0) ...[
              const SizedBox(height: 12),
              const Center(child: Text('All doses are marked taken for today.', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600))),
            ],
          ],
        );
      },
    );
  }

  static String _dateLabel(DateTime date) {
    const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const months = ['January', 'February', 'March', 'April', 'May', 'June', 'July', 'August', 'September', 'October', 'November', 'December'];
    return '${weekdays[date.weekday - 1]}, ${months[date.month - 1]} ${date.day}';
  }
}

class _DailySummaryCard extends StatelessWidget {
  const _DailySummaryCard({required this.total, required this.taken});

  final int total;
  final int taken;

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;
    final progress = total == 0 ? 0.0 : taken / total;
    return Card(
      color: primary,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Your day at a glance', style: TextStyle(color: Colors.white70, fontSize: 13, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 7),
                  Text(total == 0 ? 'No reminders set up yet' : '$taken of $total doses taken', style: const TextStyle(color: Colors.white, fontSize: 19, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 14),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress,
                      minHeight: 7,
                      backgroundColor: const Color(0x55FFFFFF),
                      valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(total == 0 ? 'Add a medicine to begin tracking' : '${total - taken} doses not marked taken', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(width: 16),
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.15), shape: BoxShape.circle),
              child: const Icon(Icons.favorite_outline_rounded, color: Colors.white, size: 28),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyScheduleCard extends StatelessWidget {
  const _EmptyScheduleCard();

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Icon(Icons.event_available_outlined, color: colors.primary, size: 27),
            const SizedBox(width: 13),
            const Expanded(child: Text('Your schedule is empty. Add a medicine and enter its instructions from your prescription.', style: TextStyle(height: 1.4))),
          ],
        ),
      ),
    );
  }
}

class _DoseCard extends StatelessWidget {
  const _DoseCard({required this.medicine, required this.time, required this.store, required this.date});

  final Medicine medicine;
  final String time;
  final MedicationStore store;
  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final record = store.recordFor(medicine.id, date, time);
    final action = record?.action;
    final timeParts = time.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);
    final formattedTime = MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay(hour: hour, minute: minute));
    final scheduledAt = DateTime(date.year, date.month, date.day, hour, minute);
    final status = switch (action) {
      DoseAction.taken => MedicationStatus.taken,
      DoseAction.skipped => MedicationStatus.skipped,
      DoseAction.notConfirmed => MedicationStatus.notConfirmed,
      null => scheduledAt.isAfter(DateTime.now())
          ? MedicationStatus.upcoming
          : MedicationStatus.notConfirmed,
    };

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Container(width: 44, height: 44, decoration: BoxDecoration(color: const Color(0xFFE2F2EF), borderRadius: BorderRadius.circular(14)), child: Icon(Icons.medication_outlined, color: Theme.of(context).colorScheme.primary)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(medicine.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text('${medicine.dosage}${medicine.strength.isEmpty ? '' : ' · ${medicine.strength}'}', style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                  const SizedBox(height: 7),
                  MedicationStatusChip(status: status),
                ],
              ),
            ),
            const SizedBox(width: 7),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(formattedTime, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                PopupMenuButton<DoseAction>(
                  tooltip: 'Record dose status',
                  icon: const Icon(Icons.more_horiz_rounded),
                  onSelected: (value) => store.recordDose(medicineId: medicine.id, date: date, time: time, action: value),
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: DoseAction.taken, child: Text('Taken')),
                    PopupMenuItem(value: DoseAction.skipped, child: Text('Skipped')),
                    PopupMenuItem(value: DoseAction.notConfirmed, child: Text('Not confirmed')),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SafetyNote extends StatelessWidget {
  const _SafetyNote({required this.color});

  final ColorScheme color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: color.secondaryContainer.withValues(alpha: 0.55), borderRadius: BorderRadius.circular(16)),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline_rounded, size: 19),
          SizedBox(width: 10),
          Expanded(child: Text('Use the directions on your original prescription. Check with your doctor or pharmacist if anything is unclear.', style: TextStyle(fontSize: 12, height: 1.4))),
        ],
      ),
    );
  }
}
