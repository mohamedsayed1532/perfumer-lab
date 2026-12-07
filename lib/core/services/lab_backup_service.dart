import 'dart:convert';
import 'dart:io';
import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:file_picker/file_picker.dart';
import 'package:perfumery_lab/core/database/app_database.dart';
import 'package:perfumery_lab/features/materials/data/materials_repository.dart';

final labBackupServiceProvider = Provider<LabBackupService>((ref) {
  final db = ref.watch(databaseProvider);
  return LabBackupService(db);
});

class LabBackupService {
  final AppDatabase _db;
  LabBackupService(this._db);

  /// Exports entire database as JSON and triggers OS share/save dialog.
  Future<void> exportDatabaseBackup() async {
    final formulas = await _db.select(_db.formulas).get();
    final items = await _db.select(_db.formulaItems).get();
    final materials = await _db.select(_db.materials).get();
    final readyOils = await _db.select(_db.readyOils).get();
    final agingBatches = await _db.select(_db.agingBatches).get();
    final evaluations = await _db.select(_db.agingEvaluations).get();

    final data = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'formulas': formulas.map((f) => f.toJson()).toList(),
      'formulaItems': items.map((i) => i.toJson()).toList(),
      'materials': materials.map((m) => m.toJson()).toList(),
      'readyOils': readyOils.map((o) => o.toJson()).toList(),
      'agingBatches': agingBatches.map((b) => b.toJson()).toList(),
      'agingEvaluations': evaluations.map((e) => e.toJson()).toList(),
    };

    final jsonString = const JsonEncoder.withIndent('  ').convert(data);
    final tempDir = await getTemporaryDirectory();
    final dateStr = DateTime.now().toIso8601String().substring(0, 10);
    final file = File('${tempDir.path}/perfumery_lab_backup_$dateStr.json');
    await file.writeAsString(jsonString);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'Perfumery Lab Database Backup ($dateStr)',
      ),
    );
  }

  /// Exports entire database as a compressed .zip archive.
  Future<void> exportZipBackup() async {
    final formulas = await _db.select(_db.formulas).get();
    final items = await _db.select(_db.formulaItems).get();
    final materials = await _db.select(_db.materials).get();
    final readyOils = await _db.select(_db.readyOils).get();
    final agingBatches = await _db.select(_db.agingBatches).get();
    final evaluations = await _db.select(_db.agingEvaluations).get();

    final data = {
      'version': 1,
      'exportedAt': DateTime.now().toIso8601String(),
      'formulas': formulas.map((f) => f.toJson()).toList(),
      'formulaItems': items.map((i) => i.toJson()).toList(),
      'materials': materials.map((m) => m.toJson()).toList(),
      'readyOils': readyOils.map((o) => o.toJson()).toList(),
      'agingBatches': agingBatches.map((b) => b.toJson()).toList(),
      'agingEvaluations': evaluations.map((e) => e.toJson()).toList(),
    };

    final jsonBytes = utf8.encode(const JsonEncoder.withIndent('  ').convert(data));
    final archive = Archive()
      ..addFile(ArchiveFile('backup.json', jsonBytes.length, jsonBytes));
    final zipBytes = ZipEncoder().encode(archive);

    final tempDir = await getTemporaryDirectory();
    final dateStr = DateTime.now().toIso8601String().substring(0, 10);
    final file = File('${tempDir.path}/perfumery_lab_backup_$dateStr.zip');
    await file.writeAsBytes(zipBytes);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'Perfumery Lab ZIP Backup ($dateStr)',
      ),
    );
  }

  /// Decodes a `.json` or `.zip` backup payload into a JSON map.
  static Map<String, dynamic> decodeBackupBytes(List<int> bytes) {
    final String content;
    if (bytes.length >= 2 && bytes[0] == 0x50 && bytes[1] == 0x4B) {
      final archive = ZipDecoder().decodeBytes(bytes);
      final jsonFiles = archive.files
          .where((f) => f.isFile && f.name.toLowerCase().endsWith('.json'))
          .toList();
      if (jsonFiles.isEmpty) {
        throw const FormatException('No JSON backup found in ZIP archive.');
      }
      final preferred = jsonFiles.firstWhere(
        (f) => f.name == 'backup.json' || f.name.endsWith('/backup.json'),
        orElse: () => jsonFiles.first,
      );
      content = utf8.decode(preferred.content as List<int>);
    } else {
      content = utf8.decode(bytes);
    }
    final decoded = jsonDecode(content);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('Backup root is not a JSON object.');
    }
    return decoded;
  }

  /// Imports database backup from a selected JSON or ZIP file.
  Future<int> importDatabaseBackup() async {
    final files = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['json', 'zip'],
    );

    if (files.isEmpty || files.first.path == null) {
      return 0; // User cancelled
    }

    final file = File(files.first.path!);
    final bytes = await file.readAsBytes();
    final Map<String, dynamic> data = decodeBackupBytes(bytes);

    return importBackupMap(data);
  }

  /// Imports parsed backup tables into the database, skipping orphaned child rows.
  Future<int> importBackupMap(Map<String, dynamic> data) async {
    int restoredCount = 0;

    await _db.transaction(() async {
      // Import parent tables first so FK references resolve cleanly.
      if (data['materials'] is List) {
        for (final item in (data['materials'] as List)) {
          final m = Material.fromJson(item as Map<String, dynamic>);
          await _db.into(_db.materials).insertOnConflictUpdate(m);
          restoredCount++;
        }
      }

      if (data['formulas'] is List) {
        for (final item in (data['formulas'] as List)) {
          final f = Formula.fromJson(item as Map<String, dynamic>);
          await _db.into(_db.formulas).insertOnConflictUpdate(f);
          restoredCount++;
        }
      }

      if (data['readyOils'] is List) {
        for (final item in (data['readyOils'] as List)) {
          final ro = ReadyOil.fromJson(item as Map<String, dynamic>);
          await _db.into(_db.readyOils).insertOnConflictUpdate(ro);
          restoredCount++;
        }
      }

      if (data['agingBatches'] is List) {
        for (final item in (data['agingBatches'] as List)) {
          final b = AgingBatche.fromJson(item as Map<String, dynamic>);
          await _db.into(_db.agingBatches).insertOnConflictUpdate(b);
          restoredCount++;
        }
      }

      // Skip orphaned child rows referencing deleted/missing parents under foreign_keys = ON.
      if (data['formulaItems'] is List) {
        final rawItems = data['formulaItems'] as List;
        if (rawItems.isNotEmpty) {
          final validFormulaIds =
              await _existingIds(_db.formulas, _db.formulas.id);
          final validMaterialIds =
              await _existingIds(_db.materials, _db.materials.id);
          for (final item in rawItems) {
            final fi = FormulaItem.fromJson(item as Map<String, dynamic>);
            if (!validFormulaIds.contains(fi.formulaId) ||
                !validMaterialIds.contains(fi.materialId)) {
              continue;
            }
            await _db.into(_db.formulaItems).insertOnConflictUpdate(fi);
          }
        }
      }

      if (data['agingEvaluations'] is List) {
        final rawEvals = data['agingEvaluations'] as List;
        if (rawEvals.isNotEmpty) {
          final validBatchIds =
              await _existingIds(_db.agingBatches, _db.agingBatches.id);
          for (final item in rawEvals) {
            final ev = AgingEvaluation.fromJson(item as Map<String, dynamic>);
            if (!validBatchIds.contains(ev.batchId)) {
              continue;
            }
            await _db.into(_db.agingEvaluations).insertOnConflictUpdate(ev);
          }
        }
      }
    });

    return restoredCount;
  }

  Future<Set<String>> _existingIds<T extends Table>(
    TableInfo<T, dynamic> table,
    GeneratedColumn<String> idColumn,
  ) async {
    final rows = await (_db.selectOnly(table)..addColumns([idColumn])).get();
    return rows.map((row) => row.read(idColumn)!).toSet();
  }

  /// Exports all Raw Materials as CSV.
  Future<void> exportMaterialsCsv() async {
    final materials = await _db.select(_db.materials).get();
    final buffer = StringBuffer();
    buffer.writeln(
        'ID,Name,PyramidNote,DilutionPercent,Solvent,StockGrams,CASNumber,BotanicalName,CostPerGram,IdealMaxPercent');

    for (final m in materials) {
      final cost = m.costPerGram;
      final maxPct = m.idealMaxPercent?.toString() ?? '';
      buffer.writeln(
        '"${m.id}","${m.name.replaceAll('"', '""')}","${m.pyramidNote}",${m.dilutionPercent},"${m.defaultSolvent ?? "Neat"}",${m.stockGrams},"${m.casNumber ?? ""}","${m.botanicalName ?? ""}",$cost,"$maxPct"',
      );
    }

    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/perfumery_materials.csv');
    await file.writeAsString(buffer.toString());

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        subject: 'Perfumery Raw Materials (CSV)',
      ),
    );
  }
}
