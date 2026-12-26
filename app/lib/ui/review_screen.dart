import 'package:flutter/material.dart';

import '../domain/models.dart';
import '../storage/repository.dart';
import 'app_controller.dart';
import 'capture_screen.dart';
import 'evidence_screen.dart';
import 'theme.dart';

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({
    super.key,
    required this.controller,
    required this.batchId,
  });

  final AppController controller;
  final String batchId;

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  final _reviewerCtrl = TextEditingController();
  final _reasonCtrl = TextEditingController();

  late final Stream<BatchView?> _batchStream;

  AppController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    _reviewerCtrl.text = c.actorAlias;
    _batchStream = c.repository.watchBatchView(widget.batchId);
  }

  @override
  void dispose() {
    _reviewerCtrl.dispose();
    _reasonCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<BatchView?>(
      stream: _batchStream,
      builder: (context, snapshot) {
        final view = snapshot.data;
        if (view == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Lab review')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
          appBar: AppBar(
            title: Text('Lab review · ${view.batch.code}'),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                view.batch.name,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Documentation review only. This does not certify water safety.',
                style: TextStyle(color: JalTheme.muted, fontSize: 13),
              ),
              const SizedBox(height: 16),
              for (final s in view.samples)
                _ReviewSampleTile(
                  sampleView: s,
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
                  onDecideSample: (kind) => _recordSampleDecision(s, kind),
                  onReopenSample: () => _reopenSample(s),
                  onRescanSample: () {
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
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Batch Disposition',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _reviewerCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Reviewer alias',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 10),
                      TextField(
                        controller: _reasonCtrl,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Reason',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      if (!view.canAccept)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            view.openConflicts > 0
                                ? 'Accept disabled: ${view.openConflicts} open conflict(s) must be superseded by rescan or decided per sample.'
                                : 'Accept disabled: all samples must be handover-matched or resolved first.',
                            style: const TextStyle(
                              color: JalTheme.danger,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: view.canAccept
                                ? () => _recordBatchDecision(DecisionKind.accept)
                                : null,
                            icon: const Icon(Icons.check_circle_outline),
                            label: const Text('Accept documentation'),
                          ),
                          OutlinedButton(
                            onPressed: () =>
                                _recordBatchDecision(DecisionKind.recollect),
                            child: const Text('Request recollection'),
                          ),
                          OutlinedButton(
                            onPressed: () =>
                                _recordBatchDecision(DecisionKind.escalate),
                            child: const Text('Escalate to supervisor'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _recordBatchDecision(DecisionKind kind) async {
    final actor = _reviewerCtrl.text.trim();
    final reason = _reasonCtrl.text.trim();
    if (actor.isEmpty || reason.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Add a reviewer alias and reason.')),
      );
      return;
    }
    await c.repository.recordDecision(
      scope: DecisionScope.batch,
      batchId: widget.batchId,
      kind: kind,
      actor: actor,
      reason: reason,
    );
    await c.syncAlerts();
  }

  Future<void> _recordSampleDecision(SampleView s, DecisionKind kind) async {
    final reasonCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('${kind.wire.toUpperCase()} · ${s.sample.bottleCode}'),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 2,
          decoration: const InputDecoration(
            labelText: 'Decision reason',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (reasonCtrl.text.trim().isEmpty) return;
              await c.repository.recordDecision(
                scope: DecisionScope.sample,
                batchId: widget.batchId,
                sampleId: s.sample.id,
                kind: kind,
                actor: _reviewerCtrl.text.trim().isEmpty
                    ? c.actorAlias
                    : _reviewerCtrl.text.trim(),
                reason: reasonCtrl.text.trim(),
              );
              await c.syncAlerts();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _reopenSample(SampleView s) async {
    final reasonCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Re-open ${s.sample.bottleCode}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Re-opening unlocks only this bottle so it can be rescanned. All other bottles remain untouched.',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: reasonCtrl,
              decoration: const InputDecoration(
                labelText: 'Reason for re-opening',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () async {
              if (reasonCtrl.text.trim().isEmpty) return;
              final priorId = s.decisions.lastOrNull?.id;
              await c.repository.recordDecision(
                scope: DecisionScope.sample,
                batchId: widget.batchId,
                sampleId: s.sample.id,
                kind: DecisionKind.reopen,
                actor: _reviewerCtrl.text.trim().isEmpty
                    ? c.actorAlias
                    : _reviewerCtrl.text.trim(),
                reason: reasonCtrl.text.trim(),
                supersedesId: priorId,
              );
              await c.syncAlerts();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Re-open sample'),
          ),
        ],
      ),
    );
  }
}

class _ReviewSampleTile extends StatelessWidget {
  const _ReviewSampleTile({
    required this.sampleView,
    required this.onEvidence,
    required this.onDecideSample,
    required this.onReopenSample,
    required this.onRescanSample,
  });

  final SampleView sampleView;
  final VoidCallback onEvidence;
  final void Function(DecisionKind) onDecideSample;
  final VoidCallback onReopenSample;
  final VoidCallback onRescanSample;

  @override
  Widget build(BuildContext context) {
    final badge = sampleStateBadge(sampleView.state);
    final isReopened = sampleView.decisions.isNotEmpty &&
        sampleView.decisions.last.kind == DecisionKind.reopen.wire;

    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${sampleView.sample.sourceLabel} · ${sampleView.sample.bottleCode} / ${sampleView.sample.labelCode}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: badge.bg,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    badge.label,
                    style: TextStyle(
                      color: badge.fg,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                TextButton(
                  onPressed: onEvidence,
                  child: const Text('Evidence'),
                ),
                if (sampleView.state == SampleState.resolved)
                  OutlinedButton(
                    onPressed: onReopenSample,
                    child: const Text('Re-open sample'),
                  )
                else ...[
                  if (isReopened || sampleView.state == SampleState.conflict)
                    OutlinedButton(
                      onPressed: onRescanSample,
                      child: const Text('Rescan'),
                    ),
                  OutlinedButton(
                    onPressed: () => onDecideSample(DecisionKind.escalate),
                    child: const Text('Escalate'),
                  ),
                  OutlinedButton(
                    onPressed: () => onDecideSample(DecisionKind.recollect),
                    child: const Text('Recollect'),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
