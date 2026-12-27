import 'package:flutter/material.dart';

import '../models/medicine.dart';

Future<Medicine?> showMedicineEditor(
  BuildContext context, {
  Medicine? initial,
  String? prescriptionId,
  String? prefillName,
  String? prefillStrength,
  String? prefillDosage,
  List<String>? prefillTimes,
  int? prefillDurationDays,
  String? prefillNotes,
}) {
  return showDialog<Medicine>(
    context: context,
    builder: (context) => _MedicineEditorDialog(
      initial: initial,
      prescriptionId: prescriptionId,
      prefillName: prefillName,
      prefillStrength: prefillStrength,
      prefillDosage: prefillDosage,
      prefillTimes: prefillTimes,
      prefillDurationDays: prefillDurationDays,
      prefillNotes: prefillNotes,
    ),
  );
}

class _MedicineEditorDialog extends StatefulWidget {
  const _MedicineEditorDialog({
    this.initial,
    this.prescriptionId,
    this.prefillName,
    this.prefillStrength,
    this.prefillDosage,
    this.prefillTimes,
    this.prefillDurationDays,
    this.prefillNotes,
  });

  final Medicine? initial;
  final String? prescriptionId;
  final String? prefillName;
  final String? prefillStrength;
  final String? prefillDosage;
  final List<String>? prefillTimes;
  final int? prefillDurationDays;
  final String? prefillNotes;

  @override
  State<_MedicineEditorDialog> createState() => _MedicineEditorDialogState();
}

class _MedicineEditorDialogState extends State<_MedicineEditorDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _strength;
  late final TextEditingController _dosage;
  late final TextEditingController _times;
  late final TextEditingController _duration;
  late final TextEditingController _notes;
  late DateTime _startDate;

  @override
  void initState() {
    super.initState();
    final medicine = widget.initial;
    _name = TextEditingController(text: medicine?.name ?? widget.prefillName ?? '');
    _strength = TextEditingController(text: medicine?.strength ?? widget.prefillStrength ?? '');
    _dosage = TextEditingController(text: medicine?.dosage ?? widget.prefillDosage ?? '');
    _times = TextEditingController(text: medicine?.times.join(', ') ?? widget.prefillTimes?.join(', ') ?? '');
    _duration = TextEditingController(text: medicine?.durationDays?.toString() ?? widget.prefillDurationDays?.toString() ?? '');
    _notes = TextEditingController(text: medicine?.notes ?? widget.prefillNotes ?? '');
    final today = DateTime.now();
    _startDate = medicine?.startDate ?? DateTime(today.year, today.month, today.day);
  }

  @override
  void dispose() {
    _name.dispose();
    _strength.dispose();
    _dosage.dispose();
    _times.dispose();
    _duration.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _chooseStartDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date != null) setState(() => _startDate = date);
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final enteredTimes = _times.text
        .split(',')
        .map((time) => time.trim())
        .toList();
    final normalizedTimes = <String>[];
    for (final time in enteredTimes) {
      final match = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(time);
      if (match == null) continue;
      final hour = int.parse(match.group(1)!);
      final minute = int.parse(match.group(2)!);
      if (hour > 23 || minute > 59) continue;
      normalizedTimes.add('${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}');
    }
    final uniqueTimes = normalizedTimes.toSet().toList()..sort();
    if (uniqueTimes.length != enteredTimes.length) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter unique times in 24-hour format, such as 08:00, 20:00.')),
      );
      return;
    }
    final duration = int.tryParse(_duration.text.trim());
    Navigator.of(context).pop(
      Medicine(
        id: widget.initial?.id ?? DateTime.now().microsecondsSinceEpoch.toString(),
        name: _name.text.trim(),
        strength: _strength.text.trim(),
        dosage: _dosage.text.trim(),
        times: uniqueTimes,
        startDate: _startDate,
        durationDays: duration,
        notes: _notes.text.trim(),
        prescriptionId: widget.initial?.prescriptionId ?? widget.prescriptionId,
        isVerified: widget.initial?.isVerified ?? widget.prescriptionId == null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.initial != null;
    return AlertDialog(
      title: Text(editing ? 'Edit medicine' : 'Add medicine'),
      content: SizedBox(
        width: 440,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Copy these details from your prescription. MediSync does not choose doses or times.', style: TextStyle(fontSize: 13, height: 1.35)),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _name,
                  autofocus: true,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Medicine name *'),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Enter the medicine name.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(controller: _strength, decoration: const InputDecoration(labelText: 'Strength (optional)', hintText: 'As written on the prescription')),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _dosage,
                  decoration: const InputDecoration(labelText: 'Dose per reminder *', hintText: 'Example: 1 tablet'),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Enter the prescribed dose.' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _times,
                  decoration: const InputDecoration(labelText: 'Reminder times *', hintText: '08:00, 20:00', helperText: 'Use 24-hour times, separated by commas.'),
                  validator: (value) => value == null || value.trim().isEmpty ? 'Enter at least one prescribed or confirmed time.' : null,
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: _chooseStartDate,
                  icon: const Icon(Icons.calendar_today_outlined, size: 18),
                  label: Text('Start date: ${_startDate.year}-${_startDate.month.toString().padLeft(2, '0')}-${_startDate.day.toString().padLeft(2, '0')}'),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _duration,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Duration in days (optional)', hintText: 'Leave blank if ongoing'),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) return null;
                    final days = int.tryParse(value.trim());
                    return days == null || days < 1 ? 'Enter a whole number greater than zero.' : null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(controller: _notes, maxLines: 2, decoration: const InputDecoration(labelText: 'Notes from prescription (optional)')),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
        FilledButton(onPressed: _save, child: Text(editing ? 'Save changes' : 'Save medicine')),
      ],
    );
  }
}
