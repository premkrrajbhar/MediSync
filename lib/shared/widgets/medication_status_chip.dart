import 'package:flutter/material.dart';

enum MedicationStatus { due, taken, upcoming, skipped, notConfirmed }

class MedicationStatusChip extends StatelessWidget {
  const MedicationStatusChip({required this.status, super.key});

  final MedicationStatus status;

  @override
  Widget build(BuildContext context) {
    final (label, icon, color) = switch (status) {
      MedicationStatus.due => ('Due now', Icons.schedule_rounded, const Color(0xFFB45F06)),
      MedicationStatus.taken => ('Taken', Icons.check_circle_rounded, const Color(0xFF137C72)),
      MedicationStatus.upcoming => ('Upcoming', Icons.access_time_rounded, const Color(0xFF52647A)),
      MedicationStatus.skipped => ('Skipped', Icons.remove_circle_outline_rounded, const Color(0xFF9A4B54)),
      MedicationStatus.notConfirmed => ('Not confirmed', Icons.help_outline_rounded, const Color(0xFF52647A)),
    };
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    );
  }
}
