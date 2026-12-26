import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../domain/intake.dart';
import '../domain/matcher.dart';
import '../domain/models.dart';
import '../domain/protocol.dart';
import '../domain/state_engine.dart';
import 'database.dart';

class SampleView {
  const SampleView({
    required this.sample,
    required this.state,
    required this.captures,
    required this.readings,
    required this.checks,
    required this.decisions,
    required this.events,
    required this.crossLinks,
    this.latestReferralReason,
    this.fieldNote,
    this.sourceConfirmed = false,
  });

  final Sample sample;
  final SampleState state;
  final List<Capture> captures;
  final List<Reading> readings;
  final List<Check> checks;
  final List<Decision> decisions;
  final List<Event> events;
  final List<Map<String, dynamic>> crossLinks;
  final String? latestReferralReason;
  final String? fieldNote;
  final bool sourceConfirmed;

  Capture? currentCaptureFor(SamplePhase phase) => captures
      .where((c) => c.phase == phase.wire && c.supersededBy == null)
      .cast<Capture?>()
      .lastOrNull;

  Check? currentCheckFor(SamplePhase phase) => checks
      .where((c) => c.phase == phase.wire && c.supersededBy == null)
      .cast<Check?>()
      .firstOrNull;
}

class BatchView {
  const BatchView({
    required this.batch,
    required this.state,
    required this.samples,
    required this.batchDecisions,
    required this.events,
    required this.openConflicts,
    required this.canAccept,
  });

  final BatchRow batch;
  final BatchState state;
  final List<SampleView> samples;
  final List<Decision> batchDecisions;
  final List<Event> events;
  final int openConflicts;
  final bool canAccept;

  Decision? get currentBatchDecision {
    if (batchDecisions.isEmpty) return null;
    final superseded = batchDecisions
        .map((d) => d.supersedesId)
        .whereType<String>()
        .toSet();
    final active =
        batchDecisions.where((d) => !superseded.contains(d.id)).toList();
    return active.isEmpty ? batchDecisions.last : active.last;
  }
}

class JalRepository {
  JalRepository(this.db, {Uuid? uuid}) : _uuid = uuid ?? const Uuid();

  final AppDatabase db;
  final Uuid _uuid;
  final StreamController<void> _changes = StreamController<void>.broadcast();

  Future<void> close() => _changes.close();

  void _notifyChange() {
    if (!_changes.isClosed) {
      _changes.add(null);
    }
  }

  String nextId() => _uuid.v4();

  int _nowMs() => DateTime.now().millisecondsSinceEpoch;

  /// Creates a batch and its samples in a single transaction.
  Future<String> createBatch({
    required String name,
    required String code,
    required List<JobSheetRow> rows,
    TaskPack pack = TaskPack.defaultTwoCode,
    bool demo = false,
    String deviceId = 'local-device',
    String actor = 'Field Worker',
  }) async {
    final cleanName = validateBatchName(name);
    validateJobSheet(rows, pack: pack);

    final batchId = nextId();
    final now = _nowMs();

    await db.transaction(() async {
      await db.into(db.batches).insert(
            BatchesCompanion.insert(
              id: batchId,
              name: cleanName,
              code: code,
              protocolId: pack.id,
              protocolVersion: Value(pack.version),
              createdAt: now,
              demo: Value(demo),
              deviceId: deviceId,
            ),
          );

      for (var i = 0; i < rows.length; i++) {
        final r = rows[i];
        await db.into(db.samples).insert(
              SamplesCompanion.insert(
                id: nextId(),
                batchId: batchId,
                sourceLabel: r.source.trim(),
                bottleCode: r.bottleCode,
                labelCode: r.labelCode,
                position: i,
              ),
            );
      }

      await db.into(db.events).insert(
            EventsCompanion.insert(
              id: nextId(),
              batchId: batchId,
              kind: 'batch_created',
              payloadJson: jsonEncode({'actor': actor, 'demo': demo}),
              at: now,
            ),
          );
    });

    _notifyChange();
    return batchId;
  }

  /// Appends a sample to an existing batch, enforcing the maxSamples cap.
  Future<String> addSampleToBatch({
    required String batchId,
    required JobSheetRow row,
    TaskPack pack = TaskPack.defaultTwoCode,
  }) async {
    return db.transaction(() async {
      final existing = await (db.select(db.samples)
            ..where((t) => t.batchId.equals(batchId)))
          .get();
      if (existing.length >= pack.maxSamples) {
        throw IntakeValidationException(
          'Use 1-${pack.maxSamples} samples per batch.',
        );
      }
      final sampleId = nextId();
      await db.into(db.samples).insert(
            SamplesCompanion.insert(
              id: sampleId,
              batchId: batchId,
              sourceLabel: row.source.trim(),
              bottleCode: row.bottleCode,
              labelCode: row.labelCode,
              position: existing.length,
            ),
          );
      return sampleId;
    });
  }

  Future<void> recordFieldNote({
    required String batchId,
    required String sampleId,
    required String note,
    bool confirmed = false,
    String? audioPath,
    int? durationMs,
  }) async {
    final now = _nowMs();
    await db.into(db.events).insert(
          EventsCompanion.insert(
            id: nextId(),
            batchId: batchId,
            sampleId: Value(sampleId),
            kind: confirmed ? 'source_confirmed' : 'field_note',
            payloadJson: jsonEncode({
              'note': note,
              'confirmed': confirmed,
              'audioPath': ?audioPath,
            }),
            at: now,
            durationMs: Value(durationMs),
          ),
        );
    _notifyChange();
  }

  Future<void> referSample({
    required String batchId,
    required String sampleId,
    required String reason,
    required String actor,
  }) async {
    final trimmed = reason.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('Referral reason is required.');
    }
    final now = _nowMs();
    await db.into(db.events).insert(
          EventsCompanion.insert(
            id: nextId(),
            batchId: batchId,
            sampleId: Value(sampleId),
            kind: 'referral',
            payloadJson: jsonEncode({'reason': trimmed, 'actor': actor}),
            at: now,
          ),
        );
    _notifyChange();
  }

  /// Records a capture, its gate result, and (if gate == good) its reading,
  /// check, and any cross-links in a single atomic transaction.
  Future<({String captureId, String? readingId, String? checkId, MatchOutcome? outcome})>
      recordCaptureAndCheck({
    required String batchId,
    required String sampleId,
    required SamplePhase phase,
    required String photoPath,
    required String photoSha256,
    required int width,
    required int height,
    required double sharpness,
    required GateClass gateClass,
    required double gateConfidence,
    required String gateReason,
    ReadingInput? reading,
    String engine = 'local_reader',
    String engineVersion = '1.0',
    String rawText = '',
    int readingDurationMs = 0,
    double minConfidence = 0.70,
    String ruleVersion = '1.0',
    int? takenAtOverride,
  }) async {
    final now = takenAtOverride ?? _nowMs();
    final captureId = nextId();

    final txResult = await db.transaction(() async {
      final batch = await (db.select(db.batches)
            ..where((t) => t.id.equals(batchId)))
          .getSingle();
      final sample = await (db.select(db.samples)
            ..where((t) => t.id.equals(sampleId)))
          .getSingle();

      // Check lock: locked batch only allows capture if this sample was
      // explicitly re-opened!
      if (batch.lockedAt != null) {
        final sampleDecisions = await (db.select(db.decisions)
              ..where((t) =>
                  t.sampleId.equals(sampleId) & t.scope.equals('sample'))
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
            .get();
        final isReopened = sampleDecisions.isNotEmpty &&
            sampleDecisions.last.kind == DecisionKind.reopen.wire;
        if (!isReopened) {
          throw StateError(
            'Batch is locked for review. Re-open this sample first.',
          );
        }
      }

      // Supersede previous captures in this (sampleId, phase)
      await (db.update(db.captures)
            ..where((t) =>
                t.sampleId.equals(sampleId) &
                t.phase.equals(phase.wire) &
                t.supersededBy.isNull()))
          .write(CapturesCompanion(supersededBy: Value(captureId)));

      await db.into(db.captures).insert(
            CapturesCompanion.insert(
              id: captureId,
              sampleId: sampleId,
              phase: phase.wire,
              photoPath: photoPath,
              photoSha256: photoSha256,
              width: width,
              height: height,
              sharpness: sharpness,
              gateClass: gateClass.wire,
              gateConfidence: gateConfidence,
              gateReason: Value(gateReason),
              takenAt: now,
            ),
          );

      if (gateClass != GateClass.good || reading == null) {
        await db.into(db.events).insert(
              EventsCompanion.insert(
                id: nextId(),
                batchId: batchId,
                sampleId: Value(sampleId),
                kind: 'gate_rejected',
                payloadJson: jsonEncode({
                  'phase': phase.wire,
                  'gateClass': gateClass.wire,
                  'reason': gateReason,
                  'captureId': captureId,
                }),
                at: now,
              ),
            );
        return (
          captureId: captureId,
          readingId: null,
          checkId: null,
          outcome: null,
        );
      }

      final readingId = nextId();
      await db.into(db.readings).insert(
            ReadingsCompanion.insert(
              id: readingId,
              captureId: captureId,
              engine: engine,
              engineVersion: engineVersion,
              rawText: rawText,
              bottleCode: Value(reading.bottleCode),
              labelCode: Value(reading.labelCode),
              confidence: reading.confidence,
              durationMs: readingDurationMs,
              error: Value(reading.error),
            ),
          );

      final evaluation = evaluateMatch(
        expectedBottle: sample.bottleCode,
        expectedLabel: sample.labelCode,
        reading: reading,
        minConfidence: minConfidence,
      );

      String? checkId;
      if (evaluation.checkResult != null) {
        checkId = nextId();
        // Supersede any existing active check for (sampleId, phase)
        await (db.update(db.checks)
              ..where((t) =>
                  t.sampleId.equals(sampleId) &
                  t.phase.equals(phase.wire) &
                  t.supersededBy.isNull()))
            .write(ChecksCompanion(supersededBy: Value(checkId)));

        await db.into(db.checks).insert(
              ChecksCompanion.insert(
                id: checkId,
                sampleId: sampleId,
                phase: phase.wire,
                expectedBottle: sample.bottleCode,
                expectedLabel: sample.labelCode,
                seenBottle: Value(reading.bottleCode),
                seenLabel: Value(reading.labelCode),
                result: evaluation.checkResult!.wire,
                readingId: readingId,
                captureId: captureId,
                ruleVersion: ruleVersion,
                createdAt: now,
              ),
            );

        if (evaluation.checkResult == CheckResult.conflict) {
          final batchSamples = await (db.select(db.samples)
                ..where((t) => t.batchId.equals(batchId)))
              .get();
          final targets = findCrossLinkTargets(
            sourceSampleId: sampleId,
            seenBottle: reading.bottleCode,
            seenLabel: reading.labelCode,
            batchSamples: batchSamples
                .map((s) => (
                      id: s.id,
                      bottleCode: s.bottleCode,
                      labelCode: s.labelCode,
                    ))
                .toList(),
          );
          for (final target in targets) {
            await db.into(db.events).insert(
                  EventsCompanion.insert(
                    id: nextId(),
                    batchId: batchId,
                    sampleId: Value(target.targetSampleId),
                    kind: 'cross_link',
                    payloadJson: jsonEncode({
                      'fromSampleId': sampleId,
                      'fromBottleCode': sample.bottleCode,
                      'checkId': checkId,
                      'matchedCode': target.matchedCode,
                      'phase': phase.wire,
                    }),
                    at: now,
                  ),
                );
          }
        }
      }

      await db.into(db.events).insert(
            EventsCompanion.insert(
              id: nextId(),
              batchId: batchId,
              sampleId: Value(sampleId),
              kind: 'scan_${evaluation.outcome.name}',
              payloadJson: jsonEncode({
                'phase': phase.wire,
                'seenBottle': reading.bottleCode,
                'seenLabel': reading.labelCode,
                'confidence': reading.confidence,
                if (reading.error != null) 'error': reading.error,
              }),
              at: now,
              durationMs: Value(readingDurationMs),
            ),
          );

      return (
        captureId: captureId,
        readingId: readingId,
        checkId: checkId,
        outcome: evaluation.outcome,
      );
    });
    _notifyChange();
    return txResult;
  }

  /// Locks a batch for review.
  Future<void> lockBatchForReview({
    required String batchId,
    required String actor,
  }) async {
    final now = _nowMs();
    await db.transaction(() async {
      await (db.update(db.batches)..where((t) => t.id.equals(batchId))).write(
        BatchesCompanion(lockedAt: Value(now)),
      );
      await db.into(db.events).insert(
            EventsCompanion.insert(
              id: nextId(),
              batchId: batchId,
              kind: 'batch_locked',
              payloadJson: jsonEncode({'actor': actor}),
              at: now,
            ),
          );
    });
    _notifyChange();
  }

  /// Records a sample-scoped or batch-scoped decision.
  Future<String> recordDecision({
    required DecisionScope scope,
    required String batchId,
    String? sampleId,
    required DecisionKind kind,
    required String actor,
    required String reason,
    String? supersedesId,
  }) async {
    if (actor.trim().isEmpty || reason.trim().isEmpty) {
      throw ArgumentError('Actor and reason are required.');
    }
    if (scope == DecisionScope.sample && sampleId == null) {
      throw ArgumentError('sampleId is required for sample-scoped decisions.');
    }

    final now = _nowMs();
    final decisionId = nextId();

    await db.transaction(() async {
      if (scope == DecisionScope.batch && kind == DecisionKind.accept) {
        final view = await getBatchView(batchId);
        if (view != null && !view.canAccept) {
          throw StateError(
            'Cannot accept batch while open conflicts or unresolved samples exist.',
          );
        }
      }

      await db.into(db.decisions).insert(
            DecisionsCompanion.insert(
              id: decisionId,
              scope: scope.wire,
              batchId: batchId,
              sampleId: Value(sampleId),
              kind: kind.wire,
              actor: actor.trim(),
              reason: reason.trim(),
              createdAt: now,
              supersedesId: Value(supersedesId),
            ),
          );

      await db.into(db.events).insert(
            EventsCompanion.insert(
              id: nextId(),
              batchId: batchId,
              sampleId: Value(sampleId),
              kind: 'decision_${kind.wire}',
              payloadJson: jsonEncode({
                'scope': scope.wire,
                'actor': actor.trim(),
                'reason': reason.trim(),
                'supersedesId': ?supersedesId,
              }),
              at: now,
            ),
          );
    });
    _notifyChange();
    return decisionId;
  }

  Future<void> deleteBatch(String batchId) async {
    await db.transaction(() async {
      final samples = await (db.select(db.samples)
            ..where((t) => t.batchId.equals(batchId)))
          .get();
      final sampleIds = samples.map((s) => s.id).toList();
      if (sampleIds.isNotEmpty) {
        await (db.delete(db.checks)
              ..where((t) => t.sampleId.isIn(sampleIds)))
            .go();
        final captures = await (db.select(db.captures)
              ..where((t) => t.sampleId.isIn(sampleIds)))
            .get();
        final captureIds = captures.map((c) => c.id).toList();
        if (captureIds.isNotEmpty) {
          await (db.delete(db.readings)
                ..where((t) => t.captureId.isIn(captureIds)))
              .go();
        }
        await (db.delete(db.captures)
              ..where((t) => t.sampleId.isIn(sampleIds)))
            .go();
      }
      await (db.delete(db.decisions)..where((t) => t.batchId.equals(batchId)))
          .go();
      await (db.delete(db.events)..where((t) => t.batchId.equals(batchId))).go();
      await (db.delete(db.samples)..where((t) => t.batchId.equals(batchId)))
          .go();
      await (db.delete(db.batches)..where((t) => t.id.equals(batchId))).go();
    });
    _notifyChange();
  }

  Future<void> deleteDemoBatches() async {
    final demos = await (db.select(db.batches)
          ..where((t) => t.demo.equals(true)))
        .get();
    for (final b in demos) {
      await deleteBatch(b.id);
    }
  }

  Future<BatchView?> getBatchView(String batchId) async {
    final batch = await (db.select(db.batches)
          ..where((t) => t.id.equals(batchId)))
        .getSingleOrNull();
    if (batch == null) return null;

    final samples = await (db.select(db.samples)
          ..where((t) => t.batchId.equals(batchId))
          ..orderBy([(t) => OrderingTerm.asc(t.position)]))
        .get();
    final sampleIds = samples.map((s) => s.id).toList();

    final captures = sampleIds.isEmpty
        ? <Capture>[]
        : await (db.select(db.captures)
              ..where((t) => t.sampleId.isIn(sampleIds))
              ..orderBy([(t) => OrderingTerm.asc(t.takenAt)]))
            .get();
    final captureIds = captures.map((c) => c.id).toList();
    final readings = captureIds.isEmpty
        ? <Reading>[]
        : await (db.select(db.readings)
              ..where((t) => t.captureId.isIn(captureIds)))
            .get();
    final checks = sampleIds.isEmpty
        ? <Check>[]
        : await (db.select(db.checks)
              ..where((t) => t.sampleId.isIn(sampleIds))
              ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
            .get();
    final decisions = await (db.select(db.decisions)
          ..where((t) => t.batchId.equals(batchId))
          ..orderBy([(t) => OrderingTerm.asc(t.createdAt)]))
        .get();
    final events = await (db.select(db.events)
          ..where((t) => t.batchId.equals(batchId))
          ..orderBy([(t) => OrderingTerm.asc(t.at)]))
        .get();

    final sampleViews = samples.map((s) {
      final sCaptures = captures.where((c) => c.sampleId == s.id).toList();
      final sCaptureIds = sCaptures.map((c) => c.id).toSet();
      final sReadings =
          readings.where((r) => sCaptureIds.contains(r.captureId)).toList();
      final sChecks = checks.where((c) => c.sampleId == s.id).toList();
      final sDecisions = decisions
          .where((d) =>
              d.scope == DecisionScope.sample.wire && d.sampleId == s.id)
          .toList();
      final sEvents = events.where((e) => e.sampleId == s.id).toList();

      final referrals =
          sEvents.where((e) => e.kind == 'referral').toList();
      final latestReferral = referrals.lastOrNull;
      final latestReferralReason = latestReferral != null
          ? (jsonDecode(latestReferral.payloadJson)['reason'] as String?)
          : null;

      final noteEvents = sEvents
          .where((e) =>
              e.kind == 'field_note' || e.kind == 'source_confirmed')
          .toList();
      String? fieldNote;
      var sourceConfirmed = false;
      if (noteEvents.isNotEmpty) {
        final payload =
            jsonDecode(noteEvents.last.payloadJson) as Map<String, dynamic>;
        fieldNote = payload['note'] as String?;
        sourceConfirmed = noteEvents.any((e) => e.kind == 'source_confirmed');
      }

      final crossLinks = sEvents
          .where((e) => e.kind == 'cross_link')
          .map((e) => jsonDecode(e.payloadJson) as Map<String, dynamic>)
          .toList();

      final derived = deriveSampleState(
        SampleHistory(
          captures: sCaptures
              .map((c) => CaptureSummary(
                    id: c.id,
                    phase: SamplePhase.fromWire(c.phase),
                    gateClass: GateClass.fromWire(c.gateClass),
                    takenAt: c.takenAt,
                    supersededBy: c.supersededBy,
                  ))
              .toList(),
          checks: sChecks
              .map((c) => CheckSummary(
                    id: c.id,
                    phase: SamplePhase.fromWire(c.phase),
                    result: CheckResult.fromWire(c.result),
                    createdAt: c.createdAt,
                    supersededBy: c.supersededBy,
                  ))
              .toList(),
          decisions: sDecisions
              .map((d) => DecisionSummary(
                    id: d.id,
                    scope: DecisionScope.fromWire(d.scope),
                    kind: DecisionKind.fromWire(d.kind),
                    createdAt: d.createdAt,
                    supersedesId: d.supersedesId,
                  ))
              .toList(),
          latestReferralAt: latestReferral?.at,
        ),
      );

      return SampleView(
        sample: s,
        state: derived,
        captures: sCaptures,
        readings: sReadings,
        checks: sChecks,
        decisions: sDecisions,
        events: sEvents,
        crossLinks: crossLinks,
        latestReferralReason: latestReferralReason,
        fieldNote: fieldNote,
        sourceConfirmed: sourceConfirmed,
      );
    }).toList();

    final states = sampleViews.map((v) => v.state).toList();
    final hasOpenReopen = sampleViews.any((v) =>
        v.decisions.isNotEmpty &&
        v.decisions.last.kind == DecisionKind.reopen.wire);

    final batchState = deriveBatchState(
      states,
      isLocked: batch.lockedAt != null,
      hasOpenReopen: hasOpenReopen,
    );

    final batchDecisions = decisions
        .where((d) => d.scope == DecisionScope.batch.wire)
        .toList();

    return BatchView(
      batch: batch,
      state: batchState,
      samples: sampleViews,
      batchDecisions: batchDecisions,
      events: events,
      openConflicts: countOpenConflicts(states),
      canAccept: canAcceptBatch(states),
    );
  }

  Future<List<BatchView>> listBatchViews() async {
    final batches = await (db.select(db.batches)
          ..orderBy([(t) => OrderingTerm.desc(t.createdAt)]))
        .get();
    final views = <BatchView>[];
    for (final b in batches) {
      final view = await getBatchView(b.id);
      if (view != null) views.add(view);
    }
    return views;
  }

  Stream<List<BatchView>> watchBatchViews() {
    return Stream.multi((controller) {
      StreamSubscription<void>? sub;
      void emit() {
        Zone.root.run(() async {
          try {
            final data = await listBatchViews();
            if (!controller.isClosed) controller.add(data);
          } catch (e, st) {
            if (!controller.isClosed) controller.addError(e, st);
          }
        });
      }

      emit();
      sub = _changes.stream.listen((_) => emit());
      controller.onCancel = () async {
        await sub?.cancel();
      };
    });
  }

  Stream<BatchView?> watchBatchView(String batchId) {
    return Stream.multi((controller) {
      StreamSubscription<void>? sub;
      void emit() {
        Zone.root.run(() async {
          try {
            final data = await getBatchView(batchId);
            if (!controller.isClosed) controller.add(data);
          } catch (e, st) {
            if (!controller.isClosed) controller.addError(e, st);
          }
        });
      }

      emit();
      sub = _changes.stream.listen((_) => emit());
      controller.onCancel = () async {
        await sub?.cancel();
      };
    });
  }
}
