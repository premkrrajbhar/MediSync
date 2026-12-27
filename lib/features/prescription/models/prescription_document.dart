class PrescriptionDocument {
  const PrescriptionDocument({
    required this.id,
    required this.fileName,
    required this.localPath,
    required this.fileType,
    required this.uploadedAt,
    required this.extractedText,
    required this.extractionStatus,
    this.isReviewed = false,
  });

  final String id;
  final String fileName;
  final String localPath;
  final String fileType;
  final DateTime uploadedAt;
  final String extractedText;
  final String extractionStatus;
  final bool isReviewed;

  Map<String, Object?> toJson() => {
        'id': id,
        'fileName': fileName,
        'localPath': localPath,
        'fileType': fileType,
        'uploadedAt': uploadedAt.toIso8601String(),
        'extractedText': extractedText,
        'extractionStatus': extractionStatus,
        'isReviewed': isReviewed,
      };

  factory PrescriptionDocument.fromJson(Map<String, Object?> json) => PrescriptionDocument(
        id: json['id']! as String,
        fileName: json['fileName']! as String,
        localPath: json['localPath']! as String,
        fileType: json['fileType']! as String,
        uploadedAt: DateTime.parse(json['uploadedAt']! as String),
        extractedText: json['extractedText'] as String? ?? '',
        extractionStatus: json['extractionStatus'] as String? ?? 'unknown',
        isReviewed: json['isReviewed'] as bool? ?? false,
      );
}
