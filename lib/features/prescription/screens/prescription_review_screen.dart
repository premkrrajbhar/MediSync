import 'dart:io';

import 'package:flutter/material.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../shared/widgets/section_heading.dart';
import '../../medication/models/medicine.dart';
import '../../medication/services/medication_store.dart';
import '../../medication/widgets/medicine_editor.dart';
import '../models/prescription_document.dart';
import '../services/ai_extraction_service.dart';

class PrescriptionReviewScreen extends StatefulWidget {
  const PrescriptionReviewScreen({required this.document, required this.store, super.key});

  final PrescriptionDocument document;
  final MedicationStore store;

  @override
  State<PrescriptionReviewScreen> createState() => _PrescriptionReviewScreenState();
}

class _PrescriptionReviewScreenState extends State<PrescriptionReviewScreen> {
  final AiExtractionService _ai = const AiExtractionService();
  AiExtractionResult? _aiResult;
  String? _aiError;
  bool _aiBusy = false;
  bool _confirmedAgainstSource = false;

  List<Medicine> get _linkedMedicines => widget.store.medicines
      .where((medicine) => medicine.prescriptionId == widget.document.id)
      .toList();

  Future<void> _runAiExtraction() async {
    setState(() {
      _aiBusy = true;
      _aiError = null;
    });
    try {
      final result = await _ai.extract(widget.document.extractedText);
      if (!mounted) return;
      setState(() => _aiResult = result);
    } on Object catch (error) {
      if (!mounted) return;
      setState(() => _aiError = error.toString());
    } finally {
      if (mounted) setState(() => _aiBusy = false);
    }
  }

  Future<void> _addMedicine({ExtractedMedicine? suggestion}) async {
    final medicine = await showMedicineEditor(
      context,
      prescriptionId: widget.document.id,
      prefillName: suggestion?.name,
      prefillStrength: suggestion?.strength,
      prefillDosage: suggestion?.dosage,
      prefillTimes: suggestion?.times,
      prefillDurationDays: suggestion?.durationDays,
      prefillNotes: [suggestion?.foodInstructions, suggestion?.specialInstructions]
          .whereType<String>()
          .where((value) => value.trim().isNotEmpty)
          .join(' · '),
    );
    if (medicine != null) await widget.store.addMedicine(medicine);
  }

  Future<void> _editMedicine(Medicine medicine) async {
    final edited = await showMedicineEditor(context, initial: medicine);
    if (edited != null) await widget.store.updateMedicine(edited);
  }

  Future<void> _completeReview() async {
    final completed = await widget.store.completePrescriptionReview(widget.document.id);
    if (!mounted) return;
    if (!completed) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Add at least one medicine from this prescription first.')));
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Prescription review completed. Reminders can now be scheduled.')));
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final file = File(widget.document.localPath);
    return Scaffold(
      appBar: AppBar(title: const Text('Review prescription')),
      body: AnimatedBuilder(
        animation: widget.store,
        builder: (context, _) {
          final linkedMedicines = _linkedMedicines;
          return ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              Text(widget.document.fileName, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              Text('Original document stays on this device.', style: TextStyle(color: colors.onSurfaceVariant, fontSize: 12)),
              const SizedBox(height: 14),
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  height: 320,
                  width: double.infinity,
                  color: Colors.white,
                  child: !file.existsSync()
                      ? const Center(child: Text('The saved document file could not be found.'))
                      : widget.document.fileType == 'pdf'
                          ? PdfViewer.file(widget.document.localPath)
                          : Image.file(file, fit: BoxFit.contain, errorBuilder: (context, error, stackTrace) => const Center(child: Text('Image preview is unavailable.'))),
                ),
              ),
              const SizedBox(height: 16),
              const SectionHeading(title: 'Extracted text'),
              const SizedBox(height: 8),
              if (widget.document.extractedText.isEmpty)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Text(
                      widget.document.extractionStatus == 'failed'
                          ? 'Text extraction failed. You can still inspect the document and enter its details manually.'
                          : 'No readable text was found. Check the original document and enter any medicine details manually.',
                    ),
                  ),
                )
              else
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: SelectableText(widget.document.extractedText, style: const TextStyle(fontSize: 13, height: 1.45)),
                  ),
                ),
              const SizedBox(height: 16),
              const SectionHeading(title: 'AI extraction'),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('AI suggestions are unverified. Compare every field with the original prescription.', style: TextStyle(fontSize: 13, height: 1.4)),
                      const SizedBox(height: 10),
                      FilledButton.tonalIcon(
                        onPressed: _aiBusy || widget.document.extractedText.isEmpty || !_ai.isConfigured ? null : _runAiExtraction,
                        icon: _aiBusy
                            ? const SizedBox(width: 17, height: 17, child: CircularProgressIndicator(strokeWidth: 2))
                            : const Icon(Icons.auto_awesome_outlined),
                        label: Text(_aiBusy ? 'Extracting…' : 'Extract medicine details'),
                      ),
                      if (!_ai.isConfigured) ...[
                        const SizedBox(height: 8),
                        Text('The secure AI backend is not connected yet. See docs/ai_backend_contract.md to configure it.', style: TextStyle(fontSize: 12, color: colors.onSurfaceVariant, height: 1.35)),
                      ],
                      if (_aiError != null) ...[
                        const SizedBox(height: 8),
                        Text(_aiError!, style: TextStyle(color: colors.error, fontSize: 12)),
                      ],
                    ],
                  ),
                ),
              ),
              if (_aiResult case final result?) ...[
                if (result.warnings.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  for (final warning in result.warnings)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Text('• $warning', style: TextStyle(color: colors.error, fontSize: 12)),
                    ),
                ],
                const SizedBox(height: 10),
                if (result.medicines.isEmpty)
                  const Text('The backend returned no medicine candidates.')
                else
                  for (var index = 0; index < result.medicines.length; index++)
                    _SuggestionCard(
                      index: index + 1,
                      suggestion: result.medicines[index],
                      onAdd: () => _addMedicine(suggestion: result.medicines[index]),
                    ),
              ],
              const SizedBox(height: 18),
              SectionHeading(title: 'Medicine entries (${linkedMedicines.length})'),
              const SizedBox(height: 8),
              if (linkedMedicines.isEmpty)
                const Card(child: Padding(padding: EdgeInsets.all(14), child: Text('Add medicine details from the original prescription. Entries remain inactive until you complete this review.')))
              else
                for (final medicine in linkedMedicines)
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.medication_outlined),
                      title: Text(medicine.name),
                      subtitle: Text('${medicine.dosage} · ${medicine.times.join(', ')}${medicine.isVerified ? '' : ' · Not yet confirmed'}'),
                      trailing: IconButton(onPressed: () => _editMedicine(medicine), icon: const Icon(Icons.edit_outlined), tooltip: 'Edit medicine'),
                    ),
                  ),
              const SizedBox(height: 10),
              CheckboxListTile(
                value: _confirmedAgainstSource,
                onChanged: (value) => setState(() => _confirmedAgainstSource = value ?? false),
                contentPadding: EdgeInsets.zero,
                title: const Text('I checked every medicine and instruction against the original document.'),
                subtitle: const Text('Unclear instructions should be checked with a doctor or pharmacist.'),
                controlAffinity: ListTileControlAffinity.leading,
              ),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: _confirmedAgainstSource && linkedMedicines.isNotEmpty ? _completeReview : null,
                child: const Text('Confirm prescription and activate schedule'),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SuggestionCard extends StatelessWidget {
  const _SuggestionCard({required this.index, required this.suggestion, required this.onAdd});

  final int index;
  final ExtractedMedicine suggestion;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    final missing = <String>[
      if (suggestion.name == null || suggestion.name!.isEmpty) 'name',
      if (suggestion.dosage == null || suggestion.dosage!.isEmpty) 'dose',
      if (suggestion.times.isEmpty) 'time',
    ];
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Suggestion $index · ${suggestion.name ?? 'Name not extracted'}', style: const TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 5),
            Text('Strength: ${suggestion.strength ?? 'not extracted'}'),
            Text('Dose: ${suggestion.dosage ?? 'not extracted'}'),
            Text('Times: ${suggestion.times.isEmpty ? 'not extracted' : suggestion.times.join(', ')}'),
            if (suggestion.durationDays != null) Text('Duration: ${suggestion.durationDays} days'),
            if (suggestion.sourceQuote?.isNotEmpty == true) ...[
              const SizedBox(height: 6),
              Text('Source: “${suggestion.sourceQuote}”', style: const TextStyle(fontSize: 12, fontStyle: FontStyle.italic)),
            ],
            if (suggestion.uncertainFields.isNotEmpty || missing.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Needs attention: ${{...suggestion.uncertainFields, ...missing}.join(', ')}', style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 12)),
            ],
            const SizedBox(height: 8),
            OutlinedButton.icon(onPressed: onAdd, icon: const Icon(Icons.edit_outlined), label: const Text('Review and edit')),
          ],
        ),
      ),
    );
  }
}
