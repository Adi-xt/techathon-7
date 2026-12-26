import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../domain/matcher.dart';
import '../domain/models.dart';
import '../domain/speech_parser.dart';
import '../platform/camera_port.dart';
import '../services/capture_pipeline.dart';
import '../storage/repository.dart';
import 'app_controller.dart';
import 'theme.dart';

class CaptureScreen extends StatefulWidget {
  const CaptureScreen({
    super.key,
    required this.controller,
    required this.batchId,
    required this.sampleId,
  });

  final AppController controller;
  final String batchId;
  final String sampleId;

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  final _noteCtrl = TextEditingController();
  bool _busy = false;
  String? _noteError;
  bool _voiceOn = false;
  late final Stream<BatchView?> _batchStream;

  AppController get c => widget.controller;

  @override
  void initState() {
    super.initState();
    _batchStream = c.repository.watchBatchView(widget.batchId);
  }

  @override
  void dispose() {
    _noteCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 820;

    return StreamBuilder<BatchView?>(
      stream: _batchStream,
      builder: (context, snapshot) {
        final batchView = snapshot.data;
        final sampleIndex = batchView?.samples
                .indexWhere((s) => s.sample.id == widget.sampleId) ??
            -1;
        final sampleView = sampleIndex >= 0 ? batchView!.samples[sampleIndex] : null;
        if (batchView == null || sampleView == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Sample')),
            body: const Center(child: CircularProgressIndicator()),
          );
        }

        if (_noteCtrl.text.isEmpty && sampleView.fieldNote != null) {
          _noteCtrl.text = sampleView.fieldNote!;
        }

        final isCollectionDone = sampleView.state == SampleState.collected ||
            sampleView.state == SampleState.handoverMatched ||
            sampleView.state == SampleState.conflict ||
            sampleView.captures
                .any((cap) => cap.phase == SamplePhase.handover.wire);
        final phase = isCollectionDone
            ? SamplePhase.handover
            : SamplePhase.collection;
        final needsSourceConfirm = !sampleView.sourceConfirmed &&
            phase == SamplePhase.collection;
        final currentStep = needsSourceConfirm
            ? 1
            : phase == SamplePhase.collection
                ? 2
                : 3;

        final sidebar = _WorkSidebar(
          sampleNumber: sampleIndex + 1,
          totalSamples: batchView.samples.length,
          sourceLabel: sampleView.sample.sourceLabel,
          bottleCode: sampleView.sample.bottleCode,
          labelCode: sampleView.sample.labelCode,
          currentStep: currentStep,
          onAllSamples: () => Navigator.pop(context),
        );

        final mainCard = Container(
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
                    needsSourceConfirm
                        ? 'VOICE NOTE'
                        : phase == SamplePhase.collection
                            ? 'COLLECTION PHOTO'
                            : 'HANDOVER PHOTO',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.4,
                      color: JalTheme.muted,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: () {
                      setState(() => _voiceOn = !_voiceOn);
                      if (_voiceOn) {
                        c.tts.speak(
                          needsSourceConfirm
                              ? c.t(
                                  'Which source and bottle are you collecting?',
                                  'पानी कहाँ से लिया? बोतल नंबर बताइए।',
                                )
                              : c.t(
                                  'Photograph the bottle code and label together.',
                                  'बोतल और लेबल के दोनों कोड एक फोटो में लें।',
                                ),
                          hindi: c.isHindi,
                        );
                      } else {
                        c.tts.stop();
                      }
                    },
                    icon: Icon(
                      _voiceOn ? Icons.volume_up : Icons.volume_off,
                      size: 18,
                    ),
                    label: Text(_voiceOn ? 'Voice on' : 'Listen'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                needsSourceConfirm
                    ? c.t(
                        'Which source and bottle are you collecting?',
                        'पानी कहाँ से लिया? बोतल नंबर बताइए।',
                      )
                    : phase == SamplePhase.collection
                        ? c.t(
                            'Photograph the bottle code and label together.',
                            'बोतल और लेबल के दोनों कोड एक फोटो में लें।',
                          )
                        : c.t(
                            'Scan ${sampleView.sample.bottleCode} again at handover.',
                            'हस्तांतरण पर ${sampleView.sample.bottleCode} फिर स्कैन करें।',
                          ),
                style: JalTheme.serif(wide ? 34 : 26),
              ),
              const SizedBox(height: 16),
              if (needsSourceConfirm)
                _buildSourceStep(sampleView, demo: batchView.batch.demo)
              else
                _buildPhotoStep(batchView, sampleView, phase),
            ],
          ),
        );

        return Scaffold(
          appBar: AppBar(
            title: Text(batchView.batch.name),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1216),
              child: ListView(
                padding: EdgeInsets.all(wide ? 28 : 16),
                children: [
                  if (wide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(width: 280, child: sidebar),
                        const SizedBox(width: 40),
                        Expanded(child: mainCard),
                      ],
                    )
                  else ...[
                    sidebar,
                    const SizedBox(height: 16),
                    mainCard,
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSourceStep(SampleView s, {required bool demo}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          c.t(
            'Say the source name and bottle number. You can also type what you observed.',
            'स्रोत और बोतल का नंबर बोलें या नीचे लिखें।',
          ),
          style: const TextStyle(color: JalTheme.muted),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            if (c.speech.isAvailable)
              FilledButton.tonalIcon(
                onPressed: _busy
                    ? null
                    : () async {
                        setState(() => _busy = true);
                        try {
                          final text = await c.speech.recordAndTranscribe(
                            hindi: c.isHindi,
                            seconds: 5,
                          );
                          if (mounted && text.isNotEmpty) {
                            setState(() {
                              _noteCtrl.text = text;
                              _noteError = null;
                            });
                          }
                        } catch (e) {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(e.toString())),
                            );
                          }
                        } finally {
                          if (mounted) setState(() => _busy = false);
                        }
                      },
                icon: const Icon(Icons.mic, size: 18),
                label: Text(
                  _busy
                      ? c.t('Listening / transcribing…', 'सुन रहा है…')
                      : c.t('Record voice note', 'रिकॉर्ड करें'),
                ),
              ),
            if (demo)
              OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                          _noteCtrl.text =
                              '${s.sample.sourceLabel}, ${s.sample.bottleCode}';
                          _noteError = null;
                        }),
                icon: const Icon(Icons.mic_none, size: 18),
                label: Text(c.t('Use demo voice note', 'डेमो नोट')),
              ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: _noteCtrl,
          maxLines: 3,
          onChanged: (_) {
            if (_noteError != null) setState(() => _noteError = null);
          },
          decoration: InputDecoration(
            labelText: c.t('Field note', 'फ़ील्ड नोट'),
            hintText: c.t('Example: School tap, B-17', 'उदाहरण: स्कूल का नल, B-17'),
            errorText: _noteError,
            errorMaxLines: 3,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            FilledButton.icon(
              onPressed: _busy ? null : () => _confirmSource(s),
              icon: const Icon(Icons.check, size: 18),
              label: Text(c.t('Read back & confirm', 'पुष्टि करें')),
            ),
            TextButton.icon(
              onPressed: () => _showReferDialog(context),
              icon: const Icon(Icons.warning_amber_outlined, size: 18),
              label: const Text('Flag an issue'),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _confirmSource(SampleView s) async {
    final text = _noteCtrl.text.trim();
    if (text.isEmpty) {
      setState(() => _noteError = c.t(
            'Enter or record a field note first.',
            'पहले फ़ील्ड नोट लिखें या रिकॉर्ड करें।',
          ));
      return;
    }

    final parsed = parseSpeech(text);
    String? warning;
    if (parsed.safetyQuestion) {
      warning = c.t(
        'I cannot certify water safety or approve samples. Refer to the lab.',
        'मैं पानी की सुरक्षा तय नहीं कर सकती। लैब से जाँच कराएँ।',
      );
    } else if (parsed.bottle == null) {
      setState(() => _noteError = c.t(
            'Enter the B-code printed on the bottle before confirming.',
            'पुष्टि करने से पहले बोतल पर छपा B-कोड लिखें।',
          ));
      return;
    } else if (parsed.bottle != s.sample.bottleCode) {
      warning =
          'You said ${parsed.bottle}. Job sheet lists ${s.sample.bottleCode}.';
    }

    if (warning != null) {
      await c.tts.speak(warning, hindi: c.isHindi);
      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: JalTheme.paper,
          title: Text('Check this note', style: JalTheme.serif(24)),
          content: Text(warning!),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Edit note'),
            ),
            FilledButton(
              onPressed: () async {
                await c.repository.referSample(
                  batchId: widget.batchId,
                  sampleId: widget.sampleId,
                  reason: warning!,
                  actor: c.actorAlias,
                );
                await c.syncAlerts();
                if (ctx.mounted) Navigator.pop(ctx);
                if (mounted) Navigator.pop(context);
              },
              child: const Text('Refer to lab'),
            ),
          ],
        ),
      );
      return;
    }

    await c.repository.recordFieldNote(
      batchId: widget.batchId,
      sampleId: widget.sampleId,
      note: text,
      confirmed: true,
    );
  }

  Widget _buildPhotoStep(
    BatchView batchView,
    SampleView s,
    SamplePhase phase,
  ) {
    final otherSample = batchView.samples
        .where((x) => x.sample.id != s.sample.id)
        .firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Frame one bottle with the fixed B-code and its paper S-label clearly visible. Keep faces out of the photo.',
          style: TextStyle(color: JalTheme.muted),
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFFEFF4EB),
            borderRadius: BorderRadius.circular(13),
            border: Border.all(color: const Color(0xFF7DA59A)),
          ),
          child: _busy
              ? const Center(child: CircularProgressIndicator())
              : Column(
                  children: [
                    const Icon(
                      Icons.camera_alt_outlined,
                      size: 38,
                      color: JalTheme.teal,
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 12,
                      runSpacing: 10,
                      children: [
                        FilledButton.icon(
                          onPressed: () async {
                            final bytes = await c.camera.pickFromCamera();
                            if (bytes != null) await _runPipeline(phase, bytes);
                          },
                          icon: const Icon(Icons.camera_alt, size: 18),
                          label: Text(c.t('Use camera', 'कैमरा')),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            final bytes = await c.camera.pickFromGallery();
                            if (bytes != null) await _runPipeline(phase, bytes);
                          },
                          icon: const Icon(Icons.upload_outlined, size: 18),
                          label: Text(c.t('Upload photo', 'फ़ोटो चुनें')),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
        if (batchView.batch.demo) ...[
          const SizedBox(height: 18),
          const Text(
            'Demo photos',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => _runPipeline(
                          phase,
                          DemoBottleGenerator.generate(
                            bottleCode: s.sample.bottleCode,
                            labelCode: s.sample.labelCode,
                          ),
                        ),
                icon: const Icon(Icons.check_circle_outline, size: 17),
                label: const Text('Correct pair'),
              ),
              OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => _runPipeline(
                          phase,
                          DemoBottleGenerator.generate(
                            bottleCode: s.sample.bottleCode,
                            labelCode: otherSample?.sample.labelCode ?? 'S-902',
                          ),
                        ),
                icon: const Icon(Icons.warning_amber_outlined, size: 17),
                label: const Text('Swap label'),
              ),
              OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => _runPipeline(
                          phase,
                          DemoBottleGenerator.generate(
                            bottleCode: s.sample.bottleCode,
                            labelCode: s.sample.labelCode,
                            blurry: true,
                          ),
                        ),
                icon: const Icon(Icons.blur_on, size: 17),
                label: const Text('Blurry photo'),
              ),
              OutlinedButton.icon(
                onPressed: _busy
                    ? null
                    : () => _runPipeline(
                          phase,
                          DemoBottleGenerator.generate(
                            bottleCode: s.sample.bottleCode,
                            labelCode: s.sample.labelCode,
                            glare: true,
                          ),
                        ),
                icon: const Icon(Icons.wb_sunny_outlined, size: 17),
                label: const Text('Glare photo'),
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        TextButton.icon(
          onPressed: () => _showReferDialog(context),
          icon: const Icon(Icons.warning_amber_outlined, size: 18),
          label: const Text('Report missing evidence'),
        ),
      ],
    );
  }

  Future<void> _runPipeline(SamplePhase phase, Uint8List bytes) async {
    setState(() => _busy = true);
    try {
      final outcome = await c.pipeline.processPhoto(
        batchId: widget.batchId,
        sampleId: widget.sampleId,
        phase: phase,
        photoBytes: bytes,
      );
      await c.syncAlerts();
      if (!mounted) return;
      await _showOutcomeDialog(outcome);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _showOutcomeDialog(CaptureOutcome outcome) async {
    final gate = outcome.gateResult;
    final match = outcome.matchOutcome;
    String title;
    String body;
    if (gate.gateClass != GateClass.good) {
      title = 'Retake needed (${gate.gateClass.wire})';
      body = gate.reason;
    } else if (match == MatchOutcome.match) {
      title = 'Pair matched';
      body =
          'Read ${outcome.readResult?.bottleCode} / ${outcome.readResult?.labelCode}. Recorded in audit log.';
    } else if (match == MatchOutcome.conflict) {
      title = 'Label mismatch (Conflict)';
      body =
          'Saw ${outcome.readResult?.bottleCode} / ${outcome.readResult?.labelCode}. Keep both labels unchanged. Refer or rescan.';
    } else {
      title = 'Unreadable';
      body = outcome.readResult?.error ??
          'Low-confidence read. Retake a clearer photo.';
    }

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: JalTheme.paper,
        title: Text(title, style: JalTheme.serif(24)),
        content: Text(body),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              if (match == MatchOutcome.match && mounted) {
                Navigator.pop(context);
              }
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Future<void> _showReferDialog(BuildContext context) async {
    final reasonCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: JalTheme.paper,
        title: Text('Refer to the lab', style: JalTheme.serif(24)),
        content: TextField(
          controller: reasonCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'What needs review?',
            hintText: 'e.g. Label damaged or source uncertain',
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
              await c.repository.referSample(
                batchId: widget.batchId,
                sampleId: widget.sampleId,
                reason: reasonCtrl.text,
                actor: c.actorAlias,
              );
              await c.syncAlerts();
              if (ctx.mounted) Navigator.pop(ctx);
              if (mounted) Navigator.pop(context);
            },
            child: const Text('Save for review'),
          ),
        ],
      ),
    );
  }
}

class _WorkSidebar extends StatelessWidget {
  const _WorkSidebar({
    required this.sampleNumber,
    required this.totalSamples,
    required this.sourceLabel,
    required this.bottleCode,
    required this.labelCode,
    required this.currentStep,
    required this.onAllSamples,
  });

  final int sampleNumber;
  final int totalSamples;
  final String sourceLabel;
  final String bottleCode;
  final String labelCode;
  final int currentStep;
  final VoidCallback onAllSamples;

  @override
  Widget build(BuildContext context) {
    const steps = [
      'Confirm source',
      'Capture both IDs',
      'Verify handover',
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SAMPLE $sampleNumber OF $totalSamples',
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.4,
            color: JalTheme.muted,
          ),
        ),
        const SizedBox(height: 8),
        Text(sourceLabel, style: JalTheme.serif(30)),
        const SizedBox(height: 4),
        Text(
          '$bottleCode / $labelCode',
          style: const TextStyle(color: JalTheme.muted),
        ),
        const SizedBox(height: 18),
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 14,
                  backgroundColor: (i + 1) == currentStep
                      ? JalTheme.teal
                      : const Color(0xFFE9EFE7),
                  child: (i + 1) < currentStep
                      ? const Icon(Icons.check, size: 15, color: JalTheme.teal)
                      : Text(
                          '${i + 1}',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: (i + 1) == currentStep
                                ? Colors.white
                                : JalTheme.muted,
                          ),
                        ),
                ),
                const SizedBox(width: 12),
                Text(
                  steps[i],
                  style: TextStyle(
                    fontWeight: (i + 1) == currentStep
                        ? FontWeight.w700
                        : FontWeight.w400,
                    color: (i + 1) == currentStep
                        ? JalTheme.teal
                        : JalTheme.muted,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: onAllSamples,
          icon: const Icon(Icons.list_alt, size: 18),
          label: const Text('All samples'),
        ),
      ],
    );
  }
}
