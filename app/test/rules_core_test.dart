import 'package:flutter_test/flutter_test.dart';
import 'package:jalsaakshi/domain/intake.dart';
import 'package:jalsaakshi/domain/matcher.dart';
import 'package:jalsaakshi/domain/models.dart';
import 'package:jalsaakshi/domain/protocol.dart';
import 'package:jalsaakshi/domain/speech_parser.dart';
import 'package:jalsaakshi/domain/state_engine.dart';

List<List<T>> _permutations<T>(List<T> items) {
  if (items.isEmpty) return [[]];
  final result = <List<T>>[];
  for (var i = 0; i < items.length; i++) {
    final rest = [...items]..removeAt(i);
    for (final p in _permutations(rest)) {
      result.add([items[i], ...p]);
    }
  }
  return result;
}

void main() {
  group('Stage 2 Rules Core', () {
    test('120-case permutation test (23 conflicts, 1 unchanged, 96 incomplete)', () {
      final rows = List.generate(
        4,
        (i) => JobSheetRow(
          source: 'Site $i',
          bottleCode: 'B-${17 + i}',
          labelCode: 'S-${101 + i}',
        ),
      );
      validateJobSheet(rows);
      expect(
        () => validateJobSheet([rows[0], rows[0]]),
        throwsA(isA<IntakeValidationException>()),
      );

      var baseline = 0;
      var conflicts = 0;
      var correct = 0;
      var missing = 0;

      for (final order in _permutations(rows.map((r) => r.labelCode).toList())) {
        final scans = List.generate(
          4,
          (i) => ReadingInput(
            bottleCode: rows[i].bottleCode,
            labelCode: order[i],
            confidence: 0.95,
          ),
        );
        if (scans.map((s) => s.labelCode).toSet().length == 4) {
          baseline++;
        }
        final hasConflict = List.generate(4, (i) {
          return evaluateMatch(
                expectedBottle: rows[i].bottleCode,
                expectedLabel: rows[i].labelCode,
                reading: scans[i],
              ).outcome ==
              MatchOutcome.conflict;
        }).any((c) => c);

        if (hasConflict) {
          conflicts++;
        } else {
          correct++;
        }

        for (var i = 0; i < 4; i++) {
          final incomplete = evaluateMatch(
            expectedBottle: rows[i].bottleCode,
            expectedLabel: rows[i].labelCode,
            reading: ReadingInput(bottleCode: scans[i].bottleCode),
          );
          if (incomplete.outcome == MatchOutcome.incomplete) {
            missing++;
          }
        }
      }

      expect([baseline, conflicts, correct, missing], [24, 23, 1, 96]);
    });

    test('low-confidence read produces unreadable, never conflict', () {
      final eval = evaluateMatch(
        expectedBottle: 'B-17',
        expectedLabel: 'S-101',
        reading: const ReadingInput(
          bottleCode: 'B-17',
          labelCode: 'S-999',
          confidence: 0.42,
        ),
        minConfidence: 0.70,
      );
      expect(eval.outcome, MatchOutcome.unreadable);
      expect(eval.checkResult, CheckResult.unreadable);
    });

    test('intake enforces 12-sample cap and normalizes codes', () {
      expect(normCode(' b 17 '), 'B-17');
      expect(normCode('s101'), 'S-101');

      final thirteen = List.generate(
        13,
        (i) => JobSheetRow(
          source: 'Site $i',
          bottleCode: 'B-${i + 1}',
          labelCode: 'S-${i + 100}',
        ),
      );
      expect(
        () => validateJobSheet(thirteen),
        throwsA(isA<IntakeValidationException>()),
      );
    });

    test('task pack loads EY configuration and rejects missing required field', () {
      final eyPack = TaskPack.parseJsonString('''
      {
        "id": "ey_water_v1",
        "version": 1,
        "name": "EY JalSaakshi Mission 2",
        "phases": ["collection", "handover"],
        "maxSamples": 12,
        "requiredSampleFields": ["source", "bottleCode", "labelCode", "ward"],
        "bottleCodePattern": "^B-\\\\d{1,8}\$",
        "labelCodePattern": "^S-\\\\d{1,8}\$",
        "minReaderConfidence": 0.75,
        "requireExactPair": true
      }
      ''');

      expect(
        () => validateJobSheet(
          const [
            JobSheetRow(
              source: 'School tap',
              bottleCode: 'B-17',
              labelCode: 'S-101',
            ),
          ],
          pack: eyPack,
        ),
        throwsA(isA<IntakeValidationException>()),
      );

      expect(
        () => validateJobSheet(
          const [
            JobSheetRow(
              source: 'School tap',
              bottleCode: 'B-17',
              labelCode: 'S-101',
              extraFields: {'ward': 'Ward 4'},
            ),
          ],
          pack: eyPack,
        ),
        returnsNormally,
      );
    });

    test('speech parsing handles Hindi, English, Hinglish, and safety queries', () {
      expect(
        parseSpeech('स्कूल के नल से सैंपल लिया बोतल नंबर सत्रह है').bottle,
        'B-17',
      );
      expect(parseSpeech('School tap, bottle 18').bottle, 'B-18');
      expect(parseSpeech('kya yeh paani safe hai').safetyQuestion, isTrue);
    });

    test('state derivation table covers every state and conflict->rescan->match', () {
      // 1. pending
      expect(
        deriveSampleState(
          const SampleHistory(captures: [], checks: [], decisions: []),
        ),
        SampleState.pending,
      );

      // 2. retake_needed
      expect(
        deriveSampleState(
          const SampleHistory(
            captures: [
              CaptureSummary(
                id: 'c1',
                phase: SamplePhase.collection,
                gateClass: GateClass.glare,
                takenAt: 100,
              ),
            ],
            checks: [],
            decisions: [],
          ),
        ),
        SampleState.retakeNeeded,
      );

      // 3. unreadable
      expect(
        deriveSampleState(
          const SampleHistory(
            captures: [
              CaptureSummary(
                id: 'c1',
                phase: SamplePhase.collection,
                gateClass: GateClass.good,
                takenAt: 100,
              ),
            ],
            checks: [
              CheckSummary(
                id: 'k1',
                phase: SamplePhase.collection,
                result: CheckResult.unreadable,
                createdAt: 100,
              ),
            ],
            decisions: [],
          ),
        ),
        SampleState.unreadable,
      );

      // 4. collected
      expect(
        deriveSampleState(
          const SampleHistory(
            captures: [
              CaptureSummary(
                id: 'c1',
                phase: SamplePhase.collection,
                gateClass: GateClass.good,
                takenAt: 100,
              ),
            ],
            checks: [
              CheckSummary(
                id: 'k1',
                phase: SamplePhase.collection,
                result: CheckResult.match,
                createdAt: 100,
              ),
            ],
            decisions: [],
          ),
        ),
        SampleState.collected,
      );

      // 5. conflict at handover -> rescan -> match (audit keeps old conflict)
      final conflictHistory = const SampleHistory(
        captures: [
          CaptureSummary(
            id: 'c1',
            phase: SamplePhase.collection,
            gateClass: GateClass.good,
            takenAt: 100,
          ),
          CaptureSummary(
            id: 'c2',
            phase: SamplePhase.handover,
            gateClass: GateClass.good,
            takenAt: 200,
          ),
        ],
        checks: [
          CheckSummary(
            id: 'k1',
            phase: SamplePhase.collection,
            result: CheckResult.match,
            createdAt: 100,
          ),
          CheckSummary(
            id: 'k2',
            phase: SamplePhase.handover,
            result: CheckResult.conflict,
            createdAt: 200,
          ),
        ],
        decisions: [],
      );
      expect(deriveSampleState(conflictHistory), SampleState.conflict);

      final rescanHistory = const SampleHistory(
        captures: [
          CaptureSummary(
            id: 'c1',
            phase: SamplePhase.collection,
            gateClass: GateClass.good,
            takenAt: 100,
          ),
          CaptureSummary(
            id: 'c2',
            phase: SamplePhase.handover,
            gateClass: GateClass.good,
            takenAt: 200,
            supersededBy: 'c3',
          ),
          CaptureSummary(
            id: 'c3',
            phase: SamplePhase.handover,
            gateClass: GateClass.good,
            takenAt: 300,
          ),
        ],
        checks: [
          CheckSummary(
            id: 'k1',
            phase: SamplePhase.collection,
            result: CheckResult.match,
            createdAt: 100,
          ),
          CheckSummary(
            id: 'k2',
            phase: SamplePhase.handover,
            result: CheckResult.conflict,
            createdAt: 200,
            supersededBy: 'k3',
          ),
          CheckSummary(
            id: 'k3',
            phase: SamplePhase.handover,
            result: CheckResult.match,
            createdAt: 300,
          ),
        ],
        decisions: [],
      );
      expect(deriveSampleState(rescanHistory), SampleState.handoverMatched);
      expect(rescanHistory.checks.where((c) => c.result == CheckResult.conflict).length, 1);

      // 6. referred -> resolved -> reopened
      expect(
        deriveSampleState(
          const SampleHistory(
            captures: [],
            checks: [],
            decisions: [],
            latestReferralAt: 100,
          ),
        ),
        SampleState.referred,
      );
      expect(
        deriveSampleState(
          const SampleHistory(
            captures: [],
            checks: [],
            decisions: [
              DecisionSummary(
                id: 'd1',
                scope: DecisionScope.sample,
                kind: DecisionKind.escalate,
                createdAt: 200,
              ),
            ],
            latestReferralAt: 100,
          ),
        ),
        SampleState.resolved,
      );
      expect(
        deriveSampleState(
          const SampleHistory(
            captures: [],
            checks: [],
            decisions: [
              DecisionSummary(
                id: 'd1',
                scope: DecisionScope.sample,
                kind: DecisionKind.escalate,
                createdAt: 200,
              ),
              DecisionSummary(
                id: 'd2',
                scope: DecisionScope.sample,
                kind: DecisionKind.reopen,
                createdAt: 300,
                supersedesId: 'd1',
              ),
            ],
            latestReferralAt: 100,
          ),
        ),
        SampleState.pending,
      );
    });
  });
}
