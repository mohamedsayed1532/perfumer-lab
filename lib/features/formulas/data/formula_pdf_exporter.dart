import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:perfumery_lab/core/services/ifra_safety_service.dart';
import 'package:perfumery_lab/features/formulas/data/formulas_repository.dart';
import 'package:printing/printing.dart';

/// Builds and prints/shares a clean Formula Sheet & IFRA 51st compliance PDF.
class FormulaPdfExporter {
  FormulaPdfExporter._();

  static const IfraSafetyService _ifraService = IfraSafetyService();
  static final RegExp _arabicRegex = RegExp(r'[\u0600-\u06FF]');

  static pw.ThemeData? _cachedTheme;

  static Future<pw.ThemeData> _loadTheme() async {
    if (_cachedTheme != null) return _cachedTheme!;
    final regularData =
        await rootBundle.load('assets/fonts/NotoSans-Regular.ttf');
    final boldData = await rootBundle.load('assets/fonts/NotoSans-Bold.ttf');
    final arabicRegularData =
        await rootBundle.load('assets/fonts/NotoSansArabic-Regular.ttf');
    final arabicBoldData =
        await rootBundle.load('assets/fonts/NotoSansArabic-Bold.ttf');

    final regular = pw.Font.ttf(regularData);
    final bold = pw.Font.ttf(boldData);
    final arabicRegular = pw.Font.ttf(arabicRegularData);
    final arabicBold = pw.Font.ttf(arabicBoldData);

    _cachedTheme = pw.ThemeData.withFont(
      base: regular,
      bold: bold,
      fontFallback: [arabicRegular, arabicBold],
    );
    return _cachedTheme!;
  }

  static pw.TextDirection _textDirection(String text) =>
      _arabicRegex.hasMatch(text)
          ? pw.TextDirection.rtl
          : pw.TextDirection.ltr;

  static Future<Uint8List> buildFormulaPdfBytes(
    FormulaWithMaterials data, {
    String ifraCategory = 'Cat 4',
    PdfPageFormat format = PdfPageFormat.a4,
  }) async {
    final formula = data.formula;
    final items = data.items;
    final totalPpt = data.totalPpt;

    final safetyInputs = items
        .map(
          (i) => FormulaItemSafetyInput(
            id: i.item.id,
            name: i.material.name,
            partsPerThousand: i.item.partsPerThousand,
            specifiedDilutionPercent: i.item.specifiedDilutionPercent,
            idealMaxPercent: i.material.idealMaxPercent,
          ),
        )
        .toList();

    final evaluation = _ifraService.evaluateFormulaSafety(
      targetConcentrationPercent: formula.targetConcentrationPercent,
      items: safetyInputs,
    );

    final theme = await _loadTheme();
    final doc = pw.Document(theme: theme);
    final noteOrder = {'top': 0, 'heart': 1, 'base': 2};
    final sortedItems = [...items]..sort((a, b) {
        final ao = noteOrder[a.material.pyramidNote.toLowerCase()] ?? 3;
        final bo = noteOrder[b.material.pyramidNote.toLowerCase()] ?? 3;
        return ao != bo
            ? ao.compareTo(bo)
            : b.item.partsPerThousand.compareTo(a.item.partsPerThousand);
      });

    final scaleFactor = totalPpt > 0 ? 100.0 / totalPpt : 0.0;

    doc.addPage(
      pw.MultiPage(
        pageFormat: format,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'PERFUMER LAB — FORMULA SHEET',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blueGrey600,
                    ),
                  ),
                  pw.SizedBox(height: 4),
                  pw.Text(
                    formula.name,
                    textDirection: _textDirection(formula.name),
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.grey900,
                    ),
                  ),
                  pw.SizedBox(height: 2),
                  pw.Text(
                    'Version ${formula.version}  •  Target ${formula.targetConcentrationPercent.toStringAsFixed(1)}%  •  Total ${totalPpt.toStringAsFixed(2)} ppt',
                    textDirection: _textDirection(formula.version),
                    style: const pw.TextStyle(
                      fontSize: 11,
                      color: PdfColors.grey700,
                    ),
                  ),
                ],
              ),
              pw.Container(
                padding:
                    const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: pw.BoxDecoration(
                  color: evaluation.isCompliant
                      ? PdfColors.green50
                      : PdfColors.red50,
                  borderRadius: pw.BorderRadius.circular(6),
                  border: pw.Border.all(
                    color: evaluation.isCompliant
                        ? PdfColors.green700
                        : PdfColors.red700,
                    width: 0.75,
                  ),
                ),
                child: pw.Text(
                  evaluation.isCompliant
                      ? 'IFRA 51st PASS ($ifraCategory)'
                      : 'IFRA 51st ALERT (${evaluation.violations.length} issue${evaluation.violations.length == 1 ? '' : 's'})',
                  style: pw.TextStyle(
                    fontSize: 10,
                    fontWeight: pw.FontWeight.bold,
                    color: evaluation.isCompliant
                        ? PdfColors.green800
                        : PdfColors.red800,
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 18),
          pw.TableHelper.fromTextArray(
            headers: const [
              'Ingredient',
              'CAS',
              'Note',
              'Dilution',
              'PPT',
              'Weight (100g)',
              'IFRA Max',
            ],
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              fontSize: 9.5,
              color: PdfColors.white,
            ),
            headerDecoration: const pw.BoxDecoration(color: PdfColors.blue700),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellAlignment: pw.Alignment.centerLeft,
            cellPadding:
                const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 5),
            data: sortedItems.map((row) {
              final wt100 = row.item.partsPerThousand * scaleFactor;
              final maxLimit = row.material.idealMaxPercent;
              return [
                pw.Text(
                  row.material.name,
                  textDirection: _textDirection(row.material.name),
                  style: const pw.TextStyle(fontSize: 9),
                ),
                row.material.casNumber ?? '-',
                row.material.pyramidNote.toUpperCase(),
                '${row.item.specifiedDilutionPercent.toStringAsFixed(0)}%',
                row.item.partsPerThousand.toStringAsFixed(1),
                '${wt100.toStringAsFixed(2)} g',
                maxLimit != null ? '${maxLimit.toStringAsFixed(2)}%' : '-',
              ];
            }).toList(),
          ),
          pw.SizedBox(height: 16),
          pw.Divider(color: PdfColors.grey300, thickness: 0.5),
          pw.Text(
            'Generated offline by Perfumer Lab • ${DateTime.now().toIso8601String().substring(0, 10)}',
            style: const pw.TextStyle(fontSize: 8.5, color: PdfColors.grey600),
          ),
        ],
      ),
    );

    return doc.save();
  }

  static Future<void> exportAndPrintFormulaPdf(
    FormulaWithMaterials data, {
    String ifraCategory = 'Cat 4',
  }) async {
    await Printing.layoutPdf(
      name: '${data.formula.name}_formula_sheet.pdf',
      onLayout: (format) => buildFormulaPdfBytes(
        data,
        ifraCategory: ifraCategory,
        format: format,
      ),
    );
  }
}
