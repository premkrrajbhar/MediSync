import 'package:flutter/material.dart';

import '../../shared/widgets/section_heading.dart';
import 'models/medicine.dart';
import 'services/medication_store.dart';
import 'widgets/medicine_editor.dart';

class MedicinesScreen extends StatelessWidget {
  const MedicinesScreen({required this.store, super.key});

  final MedicationStore store;

  Future<void> _add(BuildContext context) async {
    final medicine = await showMedicineEditor(context);
    if (medicine != null) await store.addMedicine(medicine);
  }

  Future<void> _edit(BuildContext context, Medicine medicine) async {
    final updated = await showMedicineEditor(context, initial: medicine);
    if (updated != null) await store.updateMedicine(updated);
  }

  Future<void> _remove(BuildContext context, Medicine medicine) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove medicine?'),
        content: Text('Remove ${medicine.name} and its saved dose records from this device?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Remove')),
        ],
      ),
    );
    if (confirmed == true) await store.removeMedicine(medicine.id);
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: store,
      builder: (context, _) {
        final medicines = store.medicines;
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Row(
              children: [
                Expanded(child: Text('My medicines', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800))),
                FilledButton.icon(onPressed: () => _add(context), icon: const Icon(Icons.add_rounded), label: const Text('Add')),
              ],
            ),
            const SizedBox(height: 6),
            Text('Saved on this device', style: TextStyle(color: colors.onSurfaceVariant)),
            const SizedBox(height: 20),
            if (medicines.isEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Icon(Icons.medication_outlined, size: 36, color: colors.primary),
                      const SizedBox(height: 10),
                      const Text('No medicines added', style: TextStyle(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 5),
                      Text('Add medicine details from your prescription to create a personal schedule.', textAlign: TextAlign.center, style: TextStyle(color: colors.onSurfaceVariant, height: 1.4)),
                      const SizedBox(height: 13),
                      OutlinedButton.icon(onPressed: () => _add(context), icon: const Icon(Icons.add_rounded), label: const Text('Add a medicine')),
                    ],
                  ),
                ),
              )
            else ...[
              SectionHeading(title: 'All medicines (${medicines.length})'),
              const SizedBox(height: 12),
              for (final medicine in medicines) ...[
                _MedicineCard(
                  medicine: medicine,
                  onEdit: () => _edit(context, medicine),
                  onRemove: () => _remove(context, medicine),
                ),
                const SizedBox(height: 12),
              ],
            ],
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline_rounded, color: colors.primary),
                    const SizedBox(width: 11),
                    const Expanded(child: Text('Check each medicine and reminder time against your original prescription. Contact your pharmacist or doctor if any instruction is unclear.', style: TextStyle(fontSize: 13, height: 1.45))),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _MedicineCard extends StatelessWidget {
  const _MedicineCard({required this.medicine, required this.onEdit, required this.onRemove});

  final Medicine medicine;
  final VoidCallback onEdit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();
    final duration = medicine.durationDays == null
        ? 'Ongoing'
        : '${medicine.durationDays} days · through ${medicine.endDate!.month}/${medicine.endDate!.day}/${medicine.endDate!.year}';
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(width: 44, height: 44, decoration: BoxDecoration(color: const Color(0xFFE2F2EF), borderRadius: BorderRadius.circular(14)), child: Icon(Icons.medication_outlined, color: Theme.of(context).colorScheme.primary)),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(medicine.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                      const SizedBox(height: 3),
                      Text(medicine.strength.isEmpty ? 'Strength not entered' : medicine.strength, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 13)),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  tooltip: 'Medicine actions',
                  onSelected: (value) => value == 'edit' ? onEdit() : onRemove(),
                  itemBuilder: (context) => const [
                    PopupMenuItem(value: 'edit', child: Text('Edit')),
                    PopupMenuItem(value: 'remove', child: Text('Remove')),
                  ],
                ),
              ],
            ),
            const Padding(padding: EdgeInsets.symmetric(vertical: 14), child: Divider(height: 1)),
            Text('Dose: ${medicine.dosage}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            Text('Reminder times: ${medicine.times.map(_formatTime).join(', ')}', style: const TextStyle(fontSize: 13)),
            const SizedBox(height: 6),
            Text(duration, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, fontSize: 12)),
            if (medicine.notes.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(medicine.notes, style: const TextStyle(fontSize: 13)),
            ],
            const SizedBox(height: 8),
            Text(
              !medicine.isVerified
                  ? 'Prescription review required · reminders are not active'
                  : medicine.isActiveOn(today)
                      ? 'Included in today’s schedule'
                      : 'Outside its start date or course duration',
              style: TextStyle(color: Theme.of(context).colorScheme.primary, fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(String time) {
    final parts = time.split(':');
    final hour = int.parse(parts[0]);
    final minute = int.parse(parts[1]);
    final suffix = hour >= 12 ? 'PM' : 'AM';
    final displayHour = hour % 12 == 0 ? 12 : hour % 12;
    return '$displayHour:${minute.toString().padLeft(2, '0')} $suffix';
  }
}
