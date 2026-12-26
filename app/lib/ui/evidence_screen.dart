import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../storage/repository.dart';
import 'app_controller.dart';
import 'theme.dart';

class EvidenceScreen extends StatelessWidget {
  const EvidenceScreen({
    super.key,
    required this.controller,
    required this.batchId,
    required this.sampleId,
  });

  final AppController controller;
  final String batchId;
  final String sampleId;

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<BatchView?>(
      stream: controller.repository.watchBatchView(batchId),
      builder: (context, snapshot) {
        final batchView = snapshot.data;
        final sampleView = batchView?.samples
            .where((s) => s.sample.id == sampleId)
            .firstOrNull;
        if (batchView == null || sampleView == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Evidence')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final badge = sampleStateBadge(sampleView.state, hindi: controller.isHindi);

        return Scaffold(
          appBar: AppBar(
            title: Text('Evidence · ${sampleView.sample.bottleCode}'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${sampleView.sample.sourceLabel} (${sampleView.sample.bottleCode} / ${sampleView.sample.labelCode})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: badge.bg,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      badge.label,
                      style: TextStyle(
                        color: badge.fg,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              if (sampleView.fieldNote != null) ...[
                const SizedBox(height: 8),
                Text('Field note: ${sampleView.fieldNote}'),
              ],
              if (sampleView.latestReferralReason != null) ...[
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: JalTheme.warnBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    'Referral: ${sampleView.latestReferralReason}',
                    style: const TextStyle(color: JalTheme.warn),
                  ),
                ),
              ],
              if (sampleView.crossLinks.isNotEmpty) ...[
                const SizedBox(height: 8),
                for (final link in sampleView.crossLinks)
                  Container(
                    margin: const EdgeInsets.only(bottom: 6),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: JalTheme.warnBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: JalTheme.warn),
                    ),
                    child: Text(
                      'Cross-link: ${link['matchedCode']} appeared in scan for ${link['fromBottleCode']} (check ${link['checkId']})',
                      style: const TextStyle(color: JalTheme.warn, fontSize: 12),
                    ),
                  ),
              ],
              const SizedBox(height: 16),
              const Text(
                'Captures & Readings (append-only)',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
              ),
              const SizedBox(height: 8),
              if (sampleView.captures.isEmpty)
                const Text('No captures recorded yet.',
                    style: TextStyle(color: JalTheme.muted)),
              for (final cap in sampleView.captures)
                _CaptureEvidenceCard(
                  controller: controller,
                  cap: cap,
                  reading: sampleView.readings
                      .where((r) => r.captureId == cap.id)
                      .firstOrNull,
                  check: sampleView.checks
                      .where((k) => k.captureId == cap.id)
                      .firstOrNull,
                ),
              if (sampleView.decisions.isNotEmpty) ...[
                const SizedBox(height: 16),
                const Text(
                  'Sample Decisions',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                ),
                const SizedBox(height: 6),
                for (final d in sampleView.decisions)
                  Card(
                    child: ListTile(
                      title: Text('${d.kind.toUpperCase()} · ${d.actor}'),
                      subtitle: Text(
                        '${d.reason}${d.supersedesId != null ? " (supersedes ${d.supersedesId})" : ""}',
                      ),
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _CaptureEvidenceCard extends StatelessWidget {
  const _CaptureEvidenceCard({
    required this.controller,
    required this.cap,
    this.reading,
    this.check,
  });

  final AppController controller;
  final dynamic cap;
  final dynamic reading;
  final dynamic check;

  @override
  Widget build(BuildContext context) {
    final isSuperseded = cap.supersededBy != null;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FutureBuilder<Uint8List?>(
              future: controller.photoStore.loadPhoto(cap.photoPath as String),
              builder: (context, snap) {
                if (snap.data == null) {
                  return Container(
                    width: 84,
                    height: 84,
                    color: const Color(0xFFEDF2F1),
                    child: const Icon(Icons.image_not_supported),
                  );
                }
                return ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    snap.data!,
                    width: 84,
                    height: 84,
                    fit: BoxFit.cover,
                  ),
                );
              },
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${cap.phase.toString().toUpperCase()} · Gate: ${cap.gateClass}${isSuperseded ? " [SUPERSEDED]" : ""}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (cap.gateReason != null &&
                      (cap.gateReason as String).isNotEmpty)
                    Text(
                      cap.gateReason as String,
                      style: const TextStyle(fontSize: 12, color: JalTheme.muted),
                    ),
                  if (reading != null)
                    Text(
                      'Read (${reading.engine}): ${reading.bottleCode ?? "-"} / ${reading.labelCode ?? "-"} (${(reading.confidence * 100).round()}%)',
                      style: const TextStyle(fontSize: 12),
                    ),
                  if (check != null)
                    Text(
                      'Check: ${check.result.toString().toUpperCase()}${check.supersededBy != null ? " [SUPERSEDED]" : ""}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: check.result == 'conflict'
                            ? JalTheme.danger
                            : JalTheme.ok,
                      ),
                    ),
                  Text(
                    'sha256: ${(cap.photoSha256 as String).substring(0, 16)}…',
                    style: const TextStyle(fontSize: 11, color: JalTheme.muted),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
