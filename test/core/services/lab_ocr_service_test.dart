import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:perfumery_lab/core/services/lab_ocr_service.dart';

void main() {
  group('MaterialLabelParser.parse', () {
    test('extracts material name, CAS, and dilution from multi-line label', () {
      const sample = '''
LOT #A4412
Ambroxan 10%
CAS: 6790-58-5
DPG Dilution
NET WT 30g
''';
      final parsed = MaterialLabelParser.parse(sample);

      expect(parsed.name, 'Ambroxan');
      expect(parsed.casNumber, '6790-58-5');
      expect(parsed.dilutionPercent, 10.0);
    });

    test('handles neat label with CAS on same line and decimal dilution', () {
      const sample = 'Iso E Super 54464-57-2\n100% Neat';
      final parsed = MaterialLabelParser.parse(sample);

      expect(parsed.name, 'Iso E Super');
      expect(parsed.casNumber, '54464-57-2');
      expect(parsed.dilutionPercent, 100.0);
    });

    test('ignores out-of-range percentage and returns null on empty input', () {
      expect(MaterialLabelParser.parse('   ').name, isNull);
      final parsed = MaterialLabelParser.parse('Bergamot Calabrian\n250%');
      expect(parsed.name, 'Bergamot Calabrian');
      expect(parsed.dilutionPercent, isNull);
    });
  });

  group('LabOcrService', () {
    test('returns null when image picker is cancelled', () async {
      var extractorCalled = false;
      final service = LabOcrService(
        picker: (_) async => null,
        extractor: (_) async {
          extractorCalled = true;
          return 'unused';
        },
      );

      final result = await service.pickAndRecognizeText(ImageSource.gallery);
      expect(result, isNull);
      expect(extractorCalled, isFalse);
    });

    test('passes picked image path to extractor and trims result', () async {
      String? receivedPath;
      final service = LabOcrService(
        picker: (_) async => '/tmp/label.jpg',
        extractor: (path) async {
          receivedPath = path;
          return '  Bergamot Oil 120\nIso E Super 300  ';
        },
      );

      final result = await service.pickAndRecognizeText(ImageSource.camera);
      expect(receivedPath, '/tmp/label.jpg');
      expect(result, 'Bergamot Oil 120\nIso E Super 300');
    });
  });
}
