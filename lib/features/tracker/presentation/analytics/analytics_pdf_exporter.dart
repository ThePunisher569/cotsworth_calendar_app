import 'dart:typed_data';

import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../domain/tracker_item.dart';
import 'analytics_calculator.dart';

/// Builds vector PDF productivity & sprint reports for Cotsworth trackers and
/// dispatches them via platform share / print sheets.
abstract final class AnalyticsPdfExporter {
  static Future<bool> Function(Uint8List bytes, String filename)?
  testShareOverride;

  static Future<Uint8List> buildReportPdf({
    required List<TrackerItem> items,
    required TrackerAnalyticsSummary summary,
    required DateTime generatedAtUtc,
    String title = '13-Months Cotsworth Calendar - Tracker Analytics Report',
  }) async {
    final doc = pw.Document(title: title, author: '13-Months Calendar');
    final generatedStr = DateFormat('yyyy-MM-dd HH:mm UTC')
        .format(generatedAtUtc.toUtc());

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  title,
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Text(
                  'Generated: $generatedStr',
                  style: const pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey700,
                  ),
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 12),
          pw.Text(
            'Executive KPI Summary',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: const ['Metric', 'Value'],
            data: [
              ['Total Trackers', '${summary.totalCount}'],
              ['Completed', '${summary.completedCount}'],
              [
                'Completion Rate',
                '${summary.completionPercent.toStringAsFixed(1)}%',
              ],
              ['Overdue', '${summary.overdueCount}'],
              [
                'Estimated vs Logged',
                '${summary.totalEstimatedMinutes}m est / ${summary.totalLoggedMinutes}m logged',
              ],
              [
                'Estimation Accuracy',
                '${summary.estimationAccuracyPercent.toStringAsFixed(1)}%',
              ],
            ],
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            '4-Week Fixed Sprint Breakdown',
            style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 8),
          pw.TableHelper.fromTextArray(
            headers: const ['Week', 'Days', 'Total Items', 'Completed'],
            data: [
              for (var wk = 1; wk <= 4; wk++)
                [
                  'Week $wk',
                  'Days ${(wk - 1) * 7 + 1}-${wk * 7}',
                  '${summary.byWeek[wk]?.total ?? 0}',
                  '${summary.byWeek[wk]?.completed ?? 0}',
                ],
            ],
          ),
          if (items.isNotEmpty) ...[
            pw.SizedBox(height: 16),
            pw.Text(
              'Tracker Items (${items.length})',
              style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold),
            ),
            pw.SizedBox(height: 8),
            pw.TableHelper.fromTextArray(
              headers: const [
                'Title',
                'Category',
                'Status',
                'Cotsworth Due',
                'Effort',
              ],
              data: items
                  .map((item) {
                    final eff = item.effectiveStatus(generatedAtUtc);
                    return [
                      item.title,
                      item.category.name,
                      eff.name,
                      item.deadlineCotsworth.formatFull(),
                      '${item.loggedMinutes}/${item.estimatedMinutes}m',
                    ];
                  })
                  .toList(growable: false),
            ),
          ],
        ],
      ),
    );

    return doc.save();
  }

  static Future<bool> exportAndShare({
    required List<TrackerItem> items,
    required TrackerAnalyticsSummary summary,
    required DateTime generatedAtUtc,
    String? title,
  }) async {
    final bytes = await buildReportPdf(
      items: items,
      summary: summary,
      generatedAtUtc: generatedAtUtc,
      title: title ?? '13-Months Cotsworth Calendar - Tracker Analytics Report',
    );
    const filename = 'cotsworth_analytics_report.pdf';
    if (testShareOverride != null) {
      await testShareOverride!(bytes, filename);
      return true;
    }
    try {
      return await Printing.sharePdf(bytes: bytes, filename: filename);
    } catch (_) {
      return false;
    }
  }
}
