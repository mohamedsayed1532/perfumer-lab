import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

typedef ImageTextExtractor = Future<String> Function(String imagePath);
typedef ImagePathPicker = Future<String?> Function(ImageSource source);

/// Structured fields extracted from a raw material bottle or vial label.
class ParsedMaterialLabel {
  const ParsedMaterialLabel({
    this.name,
    this.casNumber,
    this.dilutionPercent,
  });

  final String? name;
  final String? casNumber;
  final double? dilutionPercent;
}

/// Extracts CAS number, dilution percentage, and candidate material name from OCR text.
class MaterialLabelParser {
  static final _casRegex = RegExp(r'\b\d{2,7}-\d{2}-\d\b');
  static final _dilutionRegex = RegExp(r'(?:^|\s)(\d{1,3}(?:\.\d+)?)\s*%');
  static final _metaPrefixRegex = RegExp(
    r'^(?:cas(?:\s*(?:no\.?|#|:))?|lot(?:\s*(?:no\.?|#|:))?|batch|exp(?:iry)?|net\s*wt|weight|ifra|dilution|mfg|date)\b',
    caseSensitive: false,
  );
  static final _hasLetterRegex = RegExp(r'[A-Za-z\u0600-\u06FF]');

  static ParsedMaterialLabel parse(String rawText) {
    final normalized = rawText.trim();
    if (normalized.isEmpty) return const ParsedMaterialLabel();

    final casMatch = _casRegex.firstMatch(normalized);
    final casNumber = casMatch?.group(0);

    double? dilutionPercent;
    for (final m in _dilutionRegex.allMatches(normalized)) {
      final parsed = double.tryParse(m.group(1) ?? '');
      if (parsed != null && parsed > 0 && parsed <= 100) {
        dilutionPercent = parsed;
        break;
      }
    }

    String? name;
    for (final rawLine in normalized.split(RegExp(r'\r?\n'))) {
      var line = rawLine.trim();
      if (line.isEmpty || _metaPrefixRegex.hasMatch(line)) continue;
      line = line
          .replaceAll(_casRegex, '')
          .replaceAll(_dilutionRegex, '')
          .replaceAll(RegExp(r'\s{2,}'), ' ')
          .trim();
      if (line.length >= 2 && _hasLetterRegex.hasMatch(line)) {
        name = line;
        break;
      }
    }

    return ParsedMaterialLabel(
      name: name,
      casNumber: casNumber,
      dilutionPercent: dilutionPercent,
    );
  }
}

/// 100% offline on-device OCR service backed by ML Kit Text Recognition.
class LabOcrService {
  LabOcrService({
    ImageTextExtractor? extractor,
    ImagePathPicker? picker,
  })  : _extractor = extractor ?? _defaultExtractor,
        _picker = picker ?? _defaultPicker;

  final ImageTextExtractor _extractor;
  final ImagePathPicker _picker;

  /// Picks an image from [source] and returns recognized text, or `null` if cancelled.
  Future<String?> pickAndRecognizeText(ImageSource source) async {
    final path = await _picker(source);
    if (path == null || path.isEmpty) return null;
    final text = await _extractor(path);
    return text.trim();
  }

  static Future<String?> _defaultPicker(ImageSource source) async {
    final file = await ImagePicker().pickImage(source: source);
    return file?.path;
  }

  static Future<String> _defaultExtractor(String imagePath) async {
    final recognizer = TextRecognizer(script: TextRecognitionScript.latin);
    try {
      final inputImage = InputImage.fromFilePath(imagePath);
      final recognized = await recognizer.processImage(inputImage);
      return recognized.text.trim();
    } finally {
      await recognizer.close();
    }
  }
}

final labOcrServiceProvider = Provider<LabOcrService>((ref) => LabOcrService());
