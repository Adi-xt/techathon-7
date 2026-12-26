import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:printing/printing.dart';

import '../domain/models.dart';
import '../storage/repository.dart';
import 'app_controller.dart';
import 'capture_screen.dart';
import 'evidence_screen.dart';
import 'review_screen.dart';
import 'theme.dart';

class BatchDetailScreen extends StatefulWidget {
  const BatchDetailScreen({
    super.key,
    required this.controller,
    required this.batchId,
  });

  final AppController controller;
  final String batchId;

  @override
  State<BatchDetailScreen> createState() => _BatchDetailScreenState();
}

class _BatchDetailScreenState extends State<BatchDetailScreen> {
  late final Stream<BatchView?> _batchStream;

  AppController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    _batchStream = c.repository.watchBatchView(widget.batchId);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 820;

    return StreamBuilder<BatchView?>(
      stream: _batchStream,
      builder: (context, snapshot) {
        final view = snapshot.data;
        if (view == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Batch')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        final badge = batchStateBadge(view.state, hindi: c.isHindi);
        final isLocked = view.batch.lockedAt != null;
        final rescanned = view.samples
            .where((s) =>
                s.state == SampleState.handoverMatched ||
                s.state == SampleState.resolved)
            .length;

        return Scaffold(
          appBar: AppBar(
            title: Text(view.batch.code),
            actions: [
              TextButton.icon(
                onPressed: () => _openPdfReport(context, view),
                icon: const Icon(Icons.description_outlined, size: 18),
                label: const Text('View report'),
              ),
              IconButton(
                tooltip: 'Share case file',
                icon: const Icon(Icons.share_outlined),
                onPressed: () => _shareCaseFile(context, view),
              ),
              PopupMenuButton<String>(
                onSelected: (val) async {
                  if (val == 'export') {
                    final json =
                        await c.handover.exportBatchJson(view.batch.id);
                    await Clipboard.setData(ClipboardData(text: json));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Case file JSON (with SHA-256 hashes) copied to clipboard.',
                          ),
                        ),
                      );
                    }
                  } else if (val == 'delete') {
                    await c.repository.deleteBatch(view.batch.id);
                    await c.syncAlerts();
                    if (context.mounted) Navigator.pop(context);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'export',
                    child: Text('Copy Case JSON'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text(
                      'Delete batch',
                      style: TextStyle(color: JalTheme.danger),
                    ),
                  ),
                ],
              ),
            ],
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1120),
              child: ListView(
                padding: EdgeInsets.symmetric(
                  horizontal: wide ? 32 : 16,
                  vertical: 28,
                ),
                children: [
                  Row(
                    children: [
                      Text(
                        '${view.batch.code}${view.batch.demo ? " / DEMO" : ""}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.4,
                          color: JalTheme.muted,
                        ),
                      ),
                      const SizedBox(width: 12),
                      StatusBadge(
                        label: badge.label,
                        fg: badge.fg,
                        bg: badge.bg,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    view.batch.name,
                    style: JalTheme.serif(wide ? 48 : 34),
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: EdgeInsets.all(wide ? 36 : 20),
                    decoration: BoxDecoration(
                      color: JalTheme.paper,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: JalTheme.line),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x06133F30),
                          blurRadius: 30,
                          offset: Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              isLocked
                                  ? 'Handover report'
                                  : c.t('Collection log', 'संग्रह सूची'),
                              style: JalTheme.serif(wide ? 30 : 24),
                            ),
                            Text(
                              '$rescanned / ${view.samples.length} verified',
                              style: const TextStyle(color: JalTheme.muted),
                            ),
                          ],
                        ),
                        if (view.openConflicts > 0) ...[
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: JalTheme.dangerBg,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${view.openConflicts} of ${view.samples.length} samples need attention. Keep original labels intact. Rescan or resolve in Lab review.',
                              style: const TextStyle(color: JalTheme.danger),
                            ),
                          ),
                        ],
                        if (view.currentBatchDecision != null) ...[
                          const SizedBox(height: 16),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(15),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE8F4EB),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              'Decision: ${view.currentBatchDecision!.kind.toUpperCase()} · ${view.currentBatchDecision!.actor} · ${view.currentBatchDecision!.reason}',
                              style: const TextStyle(color: Color(0xFF226055)),
                            ),
                          ),
                        ],
                        const SizedBox(height: 16),
                        for (final s in view.samples)
                          _SampleRow(
                            sampleView: s,
                            isLocked: isLocked,
                            isHindi: c.isHindi,
                            onEvidence: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => EvidenceScreen(
                                    controller: c,
                                    batchId: widget.batchId,
                                    sampleId: s.sample.id,
                                  ),
                                ),
                              );
                            },
                            onWork: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => CaptureScreen(
                                    controller: c,
                                    batchId: widget.batchId,
                                    sampleId: s.sample.id,
                                  ),
                                ),
                              );
                            },
                          ),
                        const SizedBox(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            if (!isLocked) ...[
                              FilledButton.icon(
                                onPressed: () async {
                                  await c.repository.lockBatchForReview(
                                    batchId: widget.batchId,
                                    actor: c.actorAlias,
                                  );
                                  await c.syncAlerts();
                                },
                                icon: const Icon(Icons.lock_outline, size: 18),
                                label: const Text('Send for review'),
                              ),
                              const SizedBox(width: 12),
                            ],
                            OutlinedButton.icon(
                              onPressed: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (_) => ReviewScreen(
                                      controller: c,
                                      batchId: widget.batchId,
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.science_outlined, size: 18),
                              label: const Text('Open in Lab review'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openPdfReport(BuildContext context, BatchView view) async {
    final generated = await c.report.generateBatchReport(view);
    if (!context.mounted) return;
    await Printing.layoutPdf(
      onLayout: (_) async => generated.bytes,
      name: '${view.batch.code}-handover-report.pdf',
    );
  }

  Future<void> _shareCaseFile(BuildContext context, BatchView view) async {
    final json = await c.handover.exportBatchJson(view.batch.id);
    await c.share.shareCaseFile(
      fileName: '${view.batch.code}-handover.json',
      jsonContent: json,
      subject: 'JalSaakshi Handover Case ${view.batch.code}',
      text:
          'JalSaakshi case ${view.batch.name} (${view.batch.code}). Open conflicts: ${view.openConflicts}. Import in Lab review.',
    );
  }
}

class _SampleRow extends StatelessWidget {
  const _SampleRow({
    required this.sampleView,
    required this.isLocked,
    required this.isHindi,
    required this.onEvidence,
    required this.onWork,
  });

  final SampleView sampleView;
  final bool isLocked;
  final bool isHindi;
  final VoidCallback onEvidence;
  final VoidCallback onWork;

  @override
  Widget build(BuildContext context) {
    final badge = sampleStateBadge(sampleView.state, hindi: isHindi);
    final isReopened = sampleView.decisions.isNotEmpty &&
        sampleView.decisions.last.kind == DecisionKind.reopen.wire;
    final canWork = !isLocked || isReopened;

    final actionLabel = switch (sampleView.state) {
      SampleState.pending => 'Collect',
      SampleState.retakeNeeded || SampleState.unreadable => 'Retake',
      SampleState.collected => 'Handover',
      SampleState.conflict || SampleState.handoverMatched => 'Rescan',
      SampleState.referred || SampleState.resolved => 'View',
    };

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 18),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: JalTheme.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  sampleView.sample.sourceLabel,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15.5,
                    color: JalTheme.ink,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      '${sampleView.sample.bottleCode} / ${sampleView.sample.labelCode}',
                      style: const TextStyle(
                        fontSize: 13,
                        color: JalTheme.muted,
                      ),
                    ),
                    const SizedBox(width: 10),
                    StatusBadge(
                      label: badge.label,
                      fg: badge.fg,
                      bg: badge.bg,
                    ),
                  ],
                ),
                if (sampleView.crossLinks.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    'Cross-link: ${sampleView.crossLinks.first['matchedCode']} also appeared in scan for ${sampleView.crossLinks.first['fromBottleCode']}',
                    style: const TextStyle(
                      color: JalTheme.warn,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ],
            ),
          ),
          TextButton.icon(
            onPressed: onEvidence,
            icon: const Icon(Icons.fact_check_outlined, size: 17),
            label: const Text('Evidence'),
          ),
          if (canWork &&
              sampleView.state != SampleState.referred &&
              sampleView.state != SampleState.resolved) ...[
            const SizedBox(width: 8),
            OutlinedButton.icon(
              onPressed: onWork,
              icon: const Icon(Icons.arrow_forward, size: 17),
              label: Text(actionLabel),
            ),
          ],
        ],
      ),
    );
  }
}
