import 'dart:io';
import 'package:csv/csv.dart';
import 'package:excel_plus/excel_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';

final labExportServiceProvider = Provider<LabExportService>((ref) {
  final db = ref.watch(databaseProvider);
  return LabExportService(db);
});

class LabExportService {
  final AppDatabase _db;
  LabExportService(this._db);

  static String buildMaterialsCsv(List<Material> materials) {
    final rows = <List<dynamic>>[
      [
        'ID',
        'Name',
        'CAS',
        'PyramidNote',
        'DilutionPercent',
        'StockGrams',
        'CostPerGram',
        'Density',
        'IFRAMaxPercent',
      ],
      for (final m in materials)
        [
          m.id,
          m.name,
          m.casNumber ?? '',
          m.pyramidNote,
          m.dilutionPercent,
          m.stockGrams,
          m.costPerGram,
          m.density ?? '',
          m.idealMaxPercent ?? '',
        ],
    ];
    return csv.encode(rows);
  }

  static List<int> buildMaterialsExcelBytes(List<Material> materials) {
    final book = Excel.createExcel();
    final sheet = book['Materials'];
    book.delete('Sheet1');
    sheet.appendRow([
      TextCellValue('Name'),
      TextCellValue('CAS'),
      TextCellValue('Note'),
      TextCellValue('Dilution %'),
      TextCellValue('Stock (g)'),
      TextCellValue('Cost/g'),
      TextCellValue('Density'),
      TextCellValue('IFRA Max %'),
    ]);
    for (final m in materials) {
      sheet.appendRow([
        TextCellValue(m.name),
        TextCellValue(m.casNumber ?? ''),
        TextCellValue(m.pyramidNote),
        DoubleCellValue(m.dilutionPercent),
        DoubleCellValue(m.stockGrams),
        DoubleCellValue(m.costPerGram),
        if (m.density != null)
          DoubleCellValue(m.density!)
        else
          TextCellValue(''),
        if (m.idealMaxPercent != null)
          DoubleCellValue(m.idealMaxPercent!)
        else
          TextCellValue(''),
      ]);
    }
    return book.encode() ?? <int>[];
  }

  Future<void> exportMaterialsCsv() async {
    final materials = await _db.select(_db.materials).get();
    final csvData = buildMaterialsCsv(materials);
    final tempDir = await getTemporaryDirectory();
    final dateStr = DateTime.now().toIso8601String().substring(0, 10);
    final file = File('${tempDir.path}/perfumery_materials_$dateStr.csv');
    await file.writeAsString(csvData);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'Perfumer Lab Materials ($dateStr).csv',
      ),
    );
  }

  Future<void> exportMaterialsExcel() async {
    final materials = await _db.select(_db.materials).get();
    final bytes = buildMaterialsExcelBytes(materials);
    final tempDir = await getTemporaryDirectory();
    final dateStr = DateTime.now().toIso8601String().substring(0, 10);
    final file = File('${tempDir.path}/perfumery_materials_$dateStr.xlsx');
    await file.writeAsBytes(bytes);
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'Perfumer Lab Materials ($dateStr).xlsx',
      ),
    );
  }
}
