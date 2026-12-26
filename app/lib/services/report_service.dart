import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../storage/photo_store.dart';
import '../storage/repository.dart';

class GeneratedReport {
  const GeneratedReport({
    required this.bytes,
    required this.pageCount,
    required this.orderedHashes,
  });

  final Uint8List bytes;
  final int pageCount;
  final List<String> orderedHashes;
}

/// Module 10: Deterministic PDF handover report (§7).
class ReportService {
  const ReportService({required this.photoStore});

  final PhotoStore photoStore;

  Future<GeneratedReport> generateBatchReport(BatchView view) async {
    final doc = pw.Document();
    final orderedHashes = <String>[];
    final photoImages = <String, pw.MemoryImage>{};

    for (final s in view.samples) {
      for (final cap in s.captures) {
        orderedHashes.add(cap.photoSha256);
        final bytes = await photoStore.loadPhoto(cap.photoPath);
        if (bytes != null) {
          photoImages[cap.id] = pw.MemoryImage(bytes);
        }
      }
    }

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'JalSaakshi Handover Report',
                  style: pw.TextStyle(
                    fontSize: 18,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.Text(
                  '${view.batch.code} - ${view.state.wire.toUpperCase()}',
                  style: const pw.TextStyle(fontSize: 11),
                ),
              ],
            ),
          ),
          pw.Text(
            'Batch: ${view.batch.name} (${view.batch.protocolId} v${view.batch.protocolVersion})',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Evidence record only. This report compares printed codes and cannot establish water safety or sample origin.',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
          pw.SizedBox(height: 12),
          if (view.batchDecisions.isNotEmpty) ...[
            pw.Text(
              'Batch Decisions',
              style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13),
            ),
            for (final d in view.batchDecisions)
              pw.Text('* ${d.kind.toUpperCase()} by ${d.actor}: ${d.reason}'),
            pw.SizedBox(height: 10),
          ],
          for (final s in view.samples) ...[
            pw.Container(
              padding: const pw.EdgeInsets.all(8),
              margin: const pw.EdgeInsets.only(bottom: 10),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey400),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    '${s.sample.sourceLabel} - Expected: ${s.sample.bottleCode} / ${s.sample.labelCode} [${s.state.wire}]',
                    style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
                  ),
                  if (s.fieldNote != null)
                    pw.Text('Field note: ${s.fieldNote}',
                        style: const pw.TextStyle(fontSize: 10)),
                  if (s.latestReferralReason != null)
                    pw.Text('Referral: ${s.latestReferralReason}',
                        style: const pw.TextStyle(
                            fontSize: 10, color: PdfColors.orange800)),
                  for (final k in s.checks)
                    pw.Text(
                      'Check (${k.phase}): ${k.result.toUpperCase()} | Seen: ${k.seenBottle ?? "-"} / ${k.seenLabel ?? "-"}${k.supersededBy != null ? " [SUPERSEDED]" : ""}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  for (final d in s.decisions)
                    pw.Text(
                      'Sample decision: ${d.kind.toUpperCase()} by ${d.actor} - ${d.reason}',
                      style: const pw.TextStyle(fontSize: 10),
                    ),
                  if (s.captures.isNotEmpty) ...[
                    pw.SizedBox(height: 6),
                    pw.Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final cap in s.captures)
                          pw.SizedBox(
                            width: 150,
                            child: pw.Column(
                              crossAxisAlignment: pw.CrossAxisAlignment.start,
                              children: [
                                if (photoImages[cap.id] != null)
                                  pw.Image(
                                    photoImages[cap.id]!,
                                    width: 90,
                                    height: 90,
                                    fit: pw.BoxFit.cover,
                                  ),
                                pw.Text(
                                  '${cap.phase} (${cap.gateClass})${cap.supersededBy != null ? " [OLD]" : ""}',
                                  style: const pw.TextStyle(fontSize: 8),
                                ),
                                pw.Text(
                                  'sha256: ${cap.photoSha256}',
                                  style: const pw.TextStyle(fontSize: 6.5),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
          pw.SizedBox(height: 8),
          pw.Text(
            'Activity Log (${view.events.length} events)',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 12),
          ),
          for (final ev in view.events)
            pw.Text(
              '* [${ev.kind}] ${ev.payloadJson}',
              style: const pw.TextStyle(fontSize: 8),
            ),
        ],
      ),
    );

    final bytes = await doc.save();
    return GeneratedReport(
      bytes: bytes,
      pageCount: doc.document.pdfPageList.pages.length,
      orderedHashes: orderedHashes,
    );
  }
}
