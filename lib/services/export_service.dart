import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:excel/excel.dart';
import '../models/teacher_model.dart';
import '../models/subject_model.dart';

class ExportService {
  Future<File?> exportAsPdf({
    required Map<String, dynamic> config,
    required List<String> days,
    required List<String> slots,
    required Map<String, Map<String, dynamic>> gridData,
    required int lunchAfter,
  }) async {
    try {
      final pdf = pw.Document();

      final cols = <pw.Widget>[];
      final pdfColor = PdfColors.grey400;

      double colWidth = (842.0 - 80.0 - 70.0 - 50.0) / slots.length;

      cols.add(
        pw.Column(
          children: [
            pw.Container(width: 70, height: 30, decoration: pw.BoxDecoration(border: pw.Border.all(color: pdfColor, width: 0.5)), child: pw.Center(child: pw.Text("DAYS", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)))),
            for (int d = 1; d < days.length; d++)
              pw.Container(width: 70, height: 40, decoration: pw.BoxDecoration(border: pw.Border.all(color: pdfColor, width: 0.5)), child: pw.Center(child: pw.Text(days[d], style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)))),
          ]
        )
      );

      for (int p = 0; p < slots.length; p++) {
        if (p == lunchAfter) {
          cols.add(
            pw.Column(
              children: [
                pw.Container(
                  width: 50, 
                  height: 30 + 40.0 * (days.length - 1), 
                  decoration: pw.BoxDecoration(border: pw.Border.all(color: pdfColor, width: 0.5)),
                  child: pw.Center(
                    child: pw.Transform.rotateBox(
                      angle: 1.57079633,
                      unconstrained: true,
                      child: pw.Container(
                        width: 30 + 40.0 * (days.length - 1),
                        height: 50,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          "LUNCH BREAK", 
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13, letterSpacing: 8, color: PdfColors.grey600),
                        ),
                      )
                    )
                  )
                )
              ]
            )
          );
        }

        cols.add(
          pw.Column(
            children: [
              pw.Container(width: colWidth, height: 30, decoration: pw.BoxDecoration(border: pw.Border.all(color: pdfColor, width: 0.5)), child: pw.Center(child: pw.Text(slots[p], style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9)))),
              for (int d = 1; d < days.length; d++)
                pw.Container(
                  width: colWidth, height: 40, decoration: pw.BoxDecoration(border: pw.Border.all(color: pdfColor, width: 0.5)),
                  child: pw.Center(
                    child: pw.Text(
                      gridData["${d}_$p"] != null ? "${(gridData["${d}_$p"]!['subject'] as Subject).name}\n(${(gridData["${d}_$p"]!['teacher'] as Teacher).name})" : "", 
                      style: const pw.TextStyle(fontSize: 8), 
                      textAlign: pw.TextAlign.center
                    )
                  ),
                )
            ]
          )
        );
      }

      if (lunchAfter == slots.length) {
          cols.add(
            pw.Column(
              children: [
                pw.Container(
                  width: 50, 
                  height: 30 + 40.0 * (days.length - 1), 
                  decoration: pw.BoxDecoration(border: pw.Border.all(color: pdfColor, width: 0.5)),
                  child: pw.Center(
                    child: pw.Transform.rotateBox(
                      angle: 1.57079633,
                      unconstrained: true,
                      child: pw.Container(
                        width: 30 + 40.0 * (days.length - 1),
                        height: 50,
                        alignment: pw.Alignment.center,
                        child: pw.Text(
                          "LUNCH BREAK", 
                          style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13, letterSpacing: 8, color: PdfColors.grey600),
                        ),
                      )
                    )
                  )
                )
              ]
            )
          );
      }

      pdf.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4.landscape.copyWith(
            marginTop: 40,
            marginBottom: 40,
            marginLeft: 40,
            marginRight: 40,
          ),
          build: (pw.Context context) {
            return pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.Text(
                  config['collegeName'] ?? "",
                  style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 5),
                pw.Text(
                  "${config['title']} FROM ${config['dateRange']}",
                  style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
                  textAlign: pw.TextAlign.center,
                ),
                pw.SizedBox(height: 50),
                pw.Row(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  mainAxisAlignment: pw.MainAxisAlignment.center,
                  children: cols,
                ),
                pw.SizedBox(height: 30),
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 40),
                  child: pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Text("CLASS COORDINATOR", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                      pw.Text("PRINCIPAL", style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      );

      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download/Schedula');
      } else {
        final docDir = await getApplicationDocumentsDirectory();
        directory = Directory('${docDir.path}/Schedula');
      }
      
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      final title = config['title'].toString().replaceAll(" ", "_");
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final file = File("${directory.path}/${title}_$timestamp.pdf");
      await file.writeAsBytes(await pdf.save());
      
      return file;
    } catch (e) {
      debugPrint("Error exporting PDF: $e");
      return null;
    }
  }

  Future<File?> exportAsExcel({
    required String title,
    required List<String> days,
    required List<String> slots,
    required Map<String, Map<String, dynamic>> gridData,
    required int lunchAfter,
  }) async {
    try {
      var excel = Excel.createExcel();
      var sheet = excel['Sheet1'];

      List<CellValue> headers = [TextCellValue("DAYS")];
      for (int i=0; i<slots.length; i++) {
        if (i == lunchAfter) headers.add(TextCellValue("LUNCH"));
        headers.add(TextCellValue(slots[i]));
      }
      if (lunchAfter == slots.length) headers.add(TextCellValue("LUNCH"));
      sheet.appendRow(headers);

      for (int d = 1; d < days.length; d++) {
        List<CellValue> row = [TextCellValue(days[d])];
        
        for (int p = 0; p < slots.length; p++) {
          if (p == lunchAfter) {
            row.add(d == 1 ? TextCellValue("LUNCH BREAK") : TextCellValue(""));
          }

          final cellKey = "${d}_$p";
          final assigned = gridData[cellKey];
          if (assigned != null) {
            String sub = (assigned['subject'] as Subject).name;
            String tchr = (assigned['teacher'] as Teacher).name;
            row.add(TextCellValue("$sub ($tchr)"));
          } else {
            row.add(TextCellValue("-"));
          }
        }
        if (lunchAfter == slots.length) {
          row.add(d == 1 ? TextCellValue("LUNCH BREAK") : TextCellValue(""));
        }
        sheet.appendRow(row);
      }

      int lunchColIndex = lunchAfter + 1; 
      String colLetter = String.fromCharCode(65 + lunchColIndex);
      sheet.merge(CellIndex.indexByString("${colLetter}2"), CellIndex.indexByString("${colLetter}${days.length}"));

      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download/Schedula');
      } else {
        final docDir = await getApplicationDocumentsDirectory();
        directory = Directory('${docDir.path}/Schedula');
      }
      
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final file = File("${directory.path}/${title}_$timestamp.xlsx");
      final bytes = excel.encode()!;
      await file.writeAsBytes(bytes);

      return file;
    } catch (e) {
      debugPrint("Error exporting Excel: $e");
      return null;
    }
  }
}
