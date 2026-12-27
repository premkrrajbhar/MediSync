import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/services/local_notification_service.dart';
import '../models/medicine.dart';
import '../../prescription/models/prescription_document.dart';

class MedicationStore extends ChangeNotifier {
  MedicationStore({required this.notifications});

  final LocalNotificationService notifications;
  final List<Medicine> _medicines = [];
  final List<PrescriptionDocument> _prescriptions = [];
  final Map<String, DoseRecord> _records = {};
  Future<void> _writeQueue = Future<void>.value();

  List<Medicine> get medicines => List.unmodifiable(_medicines);
  List<PrescriptionDocument> get prescriptions => List.unmodifiable(_prescriptions);

  PrescriptionDocument? prescriptionById(String id) {
    for (final prescription in _prescriptions) {
      if (prescription.id == id) return prescription;
    }
    return null;
  }

  Future<bool> enableReminders() async {
    final granted = await notifications.requestPermissions();
    if (granted) await notifications.refreshSchedules(_medicines);
    return granted;
  }

  Future<bool> remindersEnabled() => notifications.canDeliverReminders();

  Future<void> load() async {
    try {
      final file = await _dataFile();
      if (!await file.exists()) return;
      final decoded = jsonDecode(await file.readAsString()) as Map<String, Object?>;
      _medicines
        ..clear()
        ..addAll((decoded['medicines']! as List<Object?>).map(
          (entry) => Medicine.fromJson(entry! as Map<String, Object?>),
        ));
      _prescriptions
        ..clear()
        ..addAll(((decoded['prescriptions'] as List<Object?>?) ?? []).map(
          (entry) => PrescriptionDocument.fromJson(entry! as Map<String, Object?>),
        ));
      _records
        ..clear()
        ..addAll((decoded['records'] as Map<String, Object?>? ?? {}).map(
          (key, value) => MapEntry(key, DoseRecord.fromJson(value! as Map<String, Object?>)),
        ));
    } on FormatException {
      // Keep a damaged file available for manual recovery.
    } on FileSystemException {
      // Keep this session usable if local storage is unavailable.
    }
  }

  DoseRecord? recordFor(String medicineId, DateTime date, String time) =>
      _records[_recordKey(medicineId, date, time)];

  Future<void> addMedicine(Medicine medicine) async {
    _medicines.add(medicine);
    notifyListeners();
    await _persist();
    await notifications.refreshSchedules(_medicines);
  }

  Future<void> addPrescription(PrescriptionDocument prescription) async {
    _prescriptions.add(prescription);
    notifyListeners();
    await _persist();
  }

  Future<void> updatePrescription(PrescriptionDocument prescription) async {
    final index = _prescriptions.indexWhere((entry) => entry.id == prescription.id);
    if (index < 0) return;
    _prescriptions[index] = prescription;
    notifyListeners();
    await _persist();
  }

  Future<bool> completePrescriptionReview(String prescriptionId) async {
    final hasMedicine = _medicines.any((medicine) => medicine.prescriptionId == prescriptionId);
    final index = _prescriptions.indexWhere((entry) => entry.id == prescriptionId);
    if (!hasMedicine || index < 0) return false;
    for (var medicineIndex = 0; medicineIndex < _medicines.length; medicineIndex++) {
      final medicine = _medicines[medicineIndex];
      if (medicine.prescriptionId == prescriptionId) {
        _medicines[medicineIndex] = medicine.copyWith(isVerified: true);
      }
    }
    final document = _prescriptions[index];
    _prescriptions[index] = PrescriptionDocument(
      id: document.id,
      fileName: document.fileName,
      localPath: document.localPath,
      fileType: document.fileType,
      uploadedAt: document.uploadedAt,
      extractedText: document.extractedText,
      extractionStatus: document.extractionStatus,
      isReviewed: true,
    );
    notifyListeners();
    await _persist();
    await notifications.refreshSchedules(_medicines);
    return true;
  }

  Future<void> updateMedicine(Medicine medicine) async {
    final index = _medicines.indexWhere((entry) => entry.id == medicine.id);
    if (index < 0) return;
    _medicines[index] = medicine;
    notifyListeners();
    await _persist();
    await notifications.refreshSchedules(_medicines);
  }

  Future<void> removeMedicine(String id) async {
    _medicines.removeWhere((entry) => entry.id == id);
    _records.removeWhere((key, _) => key.startsWith('$id|'));
    notifyListeners();
    await _persist();
    await notifications.refreshSchedules(_medicines);
  }

  Future<void> recordDose({
    required String medicineId,
    required DateTime date,
    required String time,
    required DoseAction action,
  }) async {
    _records[_recordKey(medicineId, date, time)] = DoseRecord(
      action: action,
      actionAt: DateTime.now(),
    );
    notifyListeners();
    await _persist();
  }

  String _recordKey(String medicineId, DateTime date, String time) =>
      '$medicineId|${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}|$time';

  Future<File> _dataFile() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}${Platform.pathSeparator}medisync-data.json');
  }

  Future<void> _persist() {
    final data = jsonEncode({
      'medicines': _medicines.map((medicine) => medicine.toJson()).toList(),
      'prescriptions': _prescriptions.map((prescription) => prescription.toJson()).toList(),
      'records': _records.map((key, value) => MapEntry(key, value.toJson())),
    });
    _writeQueue = _writeQueue.then((_) async {
      final file = await _dataFile();
      await file.writeAsString(data, flush: true);
    });
    return _writeQueue;
  }
}
