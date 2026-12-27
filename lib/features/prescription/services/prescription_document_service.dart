import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfrx/pdfrx.dart';

import '../models/prescription_document.dart';

class PrescriptionDocumentService {
  static const maxFileSize = 20 * 1024 * 1024;
  final ImagePicker _imagePicker = ImagePicker();

  Future<PrescriptionDocument?> pickPdf() async {
    final selected = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['pdf'],
    );
    if (selected == null) return null;
    final length = await selected.length();
    if (length != null && length > maxFileSize) {
      throw const FileSystemException('Choose a prescription smaller than 20 MB.');
    }
    final bytes = await selected.readAsBytes();
    return _saveAndExtract(bytes, selected.name, 'pdf');
  }

  Future<PrescriptionDocument?> pickImage() async {
    final selected = await _imagePicker.pickImage(source: ImageSource.gallery, imageQuality: 92);
    if (selected == null) return null;
    return _saveAndExtract(await selected.readAsBytes(), selected.name, 'image');
  }

  Future<PrescriptionDocument?> takePhoto() async {
    final selected = await _imagePicker.pickImage(source: ImageSource.camera, imageQuality: 92);
    if (selected == null) return null;
    return _saveAndExtract(await selected.readAsBytes(), selected.name, 'image');
  }

  Future<PrescriptionDocument> _saveAndExtract(Uint8List bytes, String originalName, String kind) async {
    if (bytes.length > maxFileSize) {
      throw const FileSystemException('Choose a prescription smaller than 20 MB.');
    }
    if (bytes.isEmpty) throw const FileSystemException('The selected document is empty.');
    final appDirectory = await getApplicationDocumentsDirectory();
    final directory = Directory('${appDirectory.path}${Platform.pathSeparator}prescriptions');
    await directory.create(recursive: true);
    final safeName = originalName.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final extension = kind == 'pdf' ? '.pdf' : _imageExtension(safeName);
    final localPath = '${directory.path}${Platform.pathSeparator}$id$extension';
    await File(localPath).writeAsBytes(bytes, flush: true);

    var extractedText = '';
    var status = 'empty';
    try {
      extractedText = kind == 'pdf'
          ? await _extractPdfText(localPath)
          : await _recognizeImage(localPath);
      status = extractedText.trim().isEmpty ? 'empty' : 'extracted';
    } on Object {
      status = 'failed';
    }
    return PrescriptionDocument(
      id: id,
      fileName: safeName,
      localPath: localPath,
      fileType: kind == 'pdf' ? 'pdf' : extension.replaceFirst('.', ''),
      uploadedAt: DateTime.now(),
      extractedText: extractedText.trim(),
      extractionStatus: status,
    );
  }

  String _imageExtension(String fileName) {
    final extension = fileName.contains('.') ? fileName.split('.').last.toLowerCase() : 'jpg';
    return const {'jpg', 'jpeg', 'png', 'webp'}.contains(extension) ? '.$extension' : '.jpg';
  }

  Future<String> _extractPdfText(String path) async {
    await pdfrxFlutterInitialize();
    final document = await PdfDocument.openFile(path);
    final parts = <String>[];
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      for (var index = 0; index < document.pages.length; index++) {
        final page = document.pages[index];
        final rawText = await page.loadText();
        final pageText = rawText?.fullText.trim() ?? '';
        if (pageText.isNotEmpty) {
          parts.add(pageText);
          continue;
        }
        if (index >= 20) break;
        final width = 1800;
        final height = (width * page.height / page.width).round().clamp(1, 3600);
        final rendered = await page.render(width: width, height: height);
        if (rendered == null) continue;
        final image = await rendered.createImage();
        try {
          final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
          if (byteData == null) continue;
          final temporary = await getTemporaryDirectory();
          final rasterPath = '${temporary.path}${Platform.pathSeparator}medisync-page-$index.png';
          await File(rasterPath).writeAsBytes(byteData.buffer.asUint8List(), flush: true);
          final recognized = await recognizer.processImage(InputImage.fromFilePath(rasterPath));
          if (recognized.text.trim().isNotEmpty) parts.add(recognized.text.trim());
          await File(rasterPath).delete();
        } finally {
          image.dispose();
          rendered.dispose();
        }
      }
    } finally {
      await recognizer.close();
      await document.dispose();
    }
    return parts.join('\n\n');
  }

  Future<String> _recognizeImage(String path) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final recognized = await recognizer.processImage(InputImage.fromFilePath(path));
      return recognized.text;
    } finally {
      await recognizer.close();
    }
  }
}
