import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

class ExtractedMedicine {
  const ExtractedMedicine({
    this.name,
    this.strength,
    this.dosage,
    this.times = const [],
    this.durationDays,
    this.foodInstructions,
    this.specialInstructions,
    this.sourceQuote,
    this.uncertainFields = const [],
    this.confidence,
  });

  final String? name;
  final String? strength;
  final String? dosage;
  final List<String> times;
  final int? durationDays;
  final String? foodInstructions;
  final String? specialInstructions;
  final String? sourceQuote;
  final List<String> uncertainFields;
  final double? confidence;

  factory ExtractedMedicine.fromJson(Map<String, Object?> json) {
    final timeValues = json['times'];
    final uncertaintyValues = json['uncertain_fields'];
    final duration = json['duration_days'];
    final confidence = json['confidence'];
    return ExtractedMedicine(
      name: json['name'] as String?,
      strength: json['strength'] as String?,
      dosage: json['dosage'] as String?,
      times: timeValues is List<Object?> ? timeValues.whereType<String>().toList() : const [],
      durationDays: duration is int && duration > 0 ? duration : null,
      foodInstructions: json['food_instructions'] as String?,
      specialInstructions: json['special_instructions'] as String?,
      sourceQuote: json['source_quote'] as String?,
      uncertainFields: uncertaintyValues is List<Object?>
          ? uncertaintyValues.whereType<String>().toList()
          : const [],
      confidence: confidence is num ? confidence.toDouble().clamp(0, 1) : null,
    );
  }
}

class AiExtractionResult {
  const AiExtractionResult({required this.medicines, required this.warnings});

  final List<ExtractedMedicine> medicines;
  final List<String> warnings;

  factory AiExtractionResult.fromJson(Map<String, Object?> json) {
    final rawMedicines = json['medicines'];
    final rawWarnings = json['warnings'];
    if (rawMedicines is! List<Object?>) {
      throw const FormatException('The extraction response is missing its medicines list.');
    }
    return AiExtractionResult(
      medicines: rawMedicines
          .whereType<Map<String, Object?>>()
          .map(ExtractedMedicine.fromJson)
          .toList(),
      warnings: rawWarnings is List<Object?>
          ? rawWarnings.whereType<String>().toList()
          : const [],
    );
  }
}

class AiExtractionService {
  const AiExtractionService();

  static const endpoint = String.fromEnvironment('MEDISYNC_AI_ENDPOINT');

  bool get isConfigured => Uri.tryParse(endpoint)?.scheme == 'https';

  Future<AiExtractionResult> extract(String prescriptionText) async {
    if (!isConfigured) {
      throw StateError('AI extraction is not connected. Configure a secure HTTPS backend endpoint first.');
    }
    if (prescriptionText.trim().isEmpty) {
      throw StateError('There is no readable prescription text to send for extraction.');
    }

    final uri = Uri.parse(endpoint);
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 20);
    try {
      final request = await client.postUrl(uri).timeout(const Duration(seconds: 20));
      request.headers.contentType = ContentType.json;
      request.headers.set(HttpHeaders.acceptHeader, 'application/json');
      request.add(utf8.encode(jsonEncode({
        'schema_version': 1,
        'prescription_text': prescriptionText,
        'instructions': 'Extract only facts explicitly supported by the supplied prescription text. Do not infer or prescribe. Return null for missing fields and flag uncertainty.',
      })));
      final response = await request.close().timeout(const Duration(seconds: 60));
      final bytes = BytesBuilder(copy: false);
      await for (final chunk in response.timeout(const Duration(seconds: 60))) {
        if (bytes.length + chunk.length > 1024 * 1024) {
          throw const FormatException('The extraction response is larger than 1 MB.');
        }
        bytes.add(chunk);
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw HttpException('The extraction service returned HTTP ${response.statusCode}.');
      }
      final decoded = jsonDecode(utf8.decode(bytes.takeBytes()));
      if (decoded is! Map<String, Object?>) {
        throw const FormatException('The extraction service did not return a JSON object.');
      }
      return AiExtractionResult.fromJson(decoded);
    } finally {
      client.close(force: true);
    }
  }
}
