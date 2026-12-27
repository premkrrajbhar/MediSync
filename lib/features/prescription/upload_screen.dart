import 'package:flutter/material.dart';

import '../medication/services/medication_store.dart';
import '../medication/widgets/medicine_editor.dart';
import 'models/prescription_document.dart';
import 'screens/prescription_review_screen.dart';
import 'services/prescription_document_service.dart';
import '../../shared/widgets/section_heading.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({required this.store, super.key});

  final MedicationStore store;

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  final PrescriptionDocumentService _documents = PrescriptionDocumentService();
  bool _busy = false;

  Future<void> _import(
    Future<PrescriptionDocument?> Function() chooseDocument,
  ) async {
    setState(() => _busy = true);
    try {
      final document = await chooseDocument();
      if (document == null) return;
      await widget.store.addPrescription(document);
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) =>
              PrescriptionReviewScreen(document: document, store: widget.store),
        ),
      );
    } on Object catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not import this prescription: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _addManually() async {
    final medicine = await showMedicineEditor(context);
    if (medicine != null) await widget.store.addMedicine(medicine);
  }

  void _openReview(PrescriptionDocument document) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) =>
            PrescriptionReviewScreen(document: document, store: widget.store),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AnimatedBuilder(
      animation: widget.store,
      builder: (context, _) {
        final prescriptions = widget.store.prescriptions.reversed.toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            Text(
              'Add prescription',
              style: Theme.of(context).textTheme.headlineSmall
                  ?.copyWith(fontWeight: FontWeight.w800),
            ),
            // const SizedBox(height: 8),
            Text(
              // 'Choose a PDF or prescription photo. Text extraction runs on this device.',
              "AI-powered prescription scanning is coming soon. Stay tuned!",
              style: TextStyle(color: colors.onSurfaceVariant, height: 1.45),
            ),
            // const SizedBox(height: 20),
            Visibility(
              visible: false,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      if (_busy) ...[
                        const CircularProgressIndicator(),
                        const SizedBox(height: 12),
                        const Text('Saving document and extracting text…'),
                        const SizedBox(height: 10),
                      ],
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: null,
                          // onPressed: _busy ? null : () => _import(_documents.pickPdf),
                          icon: const Icon(Icons.picture_as_pdf_outlined),
                          label: const Text('Choose PDF'),
                        ),
                      ),
                      const SizedBox(height: 9),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: null,
                          // onPressed: _busy
                          //     ? null
                          //     : () => _import(_documents.pickImage),
                          icon: const Icon(Icons.photo_library_outlined),
                          label: const Text('Choose photo'),
                        ),
                      ),
                      // const SizedBox(height: 9),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: null,
                          // onPressed: _busy
                          //     ? null
                          //     : () => _import(_documents.takePhoto),
                          icon: const Icon(Icons.photo_camera_outlined),
                          label: const Text('Take photo'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            // const SizedBox(height: 18),
            Visibility(
              visible: false,
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.verified_user_outlined, color: colors.primary),
                      const SizedBox(width: 10),
                      const Expanded(
                        child: Text(
                          'The original file and OCR text stay on this device. If AI is configured, extracted text is sent to your HTTPS backend only after you tap the AI extraction button.',
                          style: TextStyle(fontSize: 12, height: 1.4),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const SectionHeading(title: 'Enter details manually'),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _busy ? null : _addManually,
              icon: const Icon(Icons.edit_note_rounded),
              label: const Text('Add medicine without a document'),
            ),
            if (prescriptions.isNotEmpty) ...[
              // const SizedBox(height: 24),
              // SectionHeading(
              //   title: 'Recent prescriptions (${prescriptions.length})',
              // ),
              // const SizedBox(height: 10),
              for (final prescription in prescriptions)
                Visibility(
                  visible: false,
                  child: Card(
                    child: ListTile(
                      leading: Icon(
                        prescription.fileType == 'pdf'
                            ? Icons.picture_as_pdf_outlined
                            : Icons.image_outlined,
                      ),
                      title: Text(
                        prescription.fileName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text(
                        prescription.isReviewed
                            ? 'Reviewed'
                            : '${prescription.extractionStatus} · review needed',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _openReview(prescription),
                    ),
                  ),
                ),
            ],
          ],
        );
      },
    );
  }
}
