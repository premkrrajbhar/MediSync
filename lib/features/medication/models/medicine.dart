class Medicine {
  const Medicine({
    required this.id,
    required this.name,
    required this.strength,
    required this.dosage,
    required this.times,
    required this.startDate,
    required this.durationDays,
    required this.notes,
    this.prescriptionId,
    this.isVerified = true,
  });

  final String id;
  final String name;
  final String strength;
  final String dosage;
  final List<String> times;
  final DateTime startDate;
  final int? durationDays;
  final String notes;
  final String? prescriptionId;
  final bool isVerified;

  DateTime? get endDate => durationDays == null
      ? null
      : DateTime(startDate.year, startDate.month, startDate.day + durationDays! - 1);

  Medicine copyWith({bool? isVerified}) => Medicine(
        id: id,
        name: name,
        strength: strength,
        dosage: dosage,
        times: times,
        startDate: startDate,
        durationDays: durationDays,
        notes: notes,
        prescriptionId: prescriptionId,
        isVerified: isVerified ?? this.isVerified,
      );

  bool isActiveOn(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final start = DateTime(startDate.year, startDate.month, startDate.day);
    final end = endDate;
    return !day.isBefore(start) && (end == null || !day.isAfter(end));
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'strength': strength,
        'dosage': dosage,
        'times': times,
        'startDate': startDate.toIso8601String(),
        'durationDays': durationDays,
        'notes': notes,
        'prescriptionId': prescriptionId,
        'isVerified': isVerified,
      };

  factory Medicine.fromJson(Map<String, Object?> json) => Medicine(
        id: json['id']! as String,
        name: json['name']! as String,
        strength: json['strength'] as String? ?? '',
        dosage: json['dosage']! as String,
        times: (json['times']! as List<Object?>).cast<String>(),
        startDate: DateTime.parse(json['startDate']! as String),
        durationDays: json['durationDays'] as int?,
        notes: json['notes'] as String? ?? '',
        prescriptionId: json['prescriptionId'] as String?,
        isVerified: json['isVerified'] as bool? ?? true,
      );
}

enum DoseAction { taken, skipped, notConfirmed }

class DoseRecord {
  const DoseRecord({required this.action, required this.actionAt});

  final DoseAction action;
  final DateTime actionAt;

  Map<String, Object?> toJson() => {
        'action': action.name,
        'actionAt': actionAt.toIso8601String(),
      };

  factory DoseRecord.fromJson(Map<String, Object?> json) => DoseRecord(
        action: DoseAction.values.firstWhere(
          (action) => action.name == json['action'],
          orElse: () => DoseAction.notConfirmed,
        ),
        actionAt: DateTime.tryParse(json['actionAt'] as String? ?? '') ?? DateTime.now(),
      );
}
