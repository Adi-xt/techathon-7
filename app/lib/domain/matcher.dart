import 'models.dart';

enum MatchOutcome {
  match,
  conflict,
  unreadable,
  incomplete,
}

class ReadingInput {
  const ReadingInput({
    this.bottleCode,
    this.labelCode,
    this.confidence = 1.0,
    this.error,
  });

  final String? bottleCode;
  final String? labelCode;
  final double confidence;
  final String? error;
}

class MatchEvaluation {
  const MatchEvaluation({
    required this.outcome,
    this.checkResult,
  });

  final MatchOutcome outcome;
  final CheckResult? checkResult;
}

class CrossLinkTarget {
  const CrossLinkTarget({
    required this.targetSampleId,
    required this.targetBottleCode,
    required this.matchedCode,
  });

  final String targetSampleId;
  final String targetBottleCode;
  final String matchedCode;
}

/// Compares expected pair against a reading.
///
/// Enforces the plan's two core safety rules (§9):
/// 1. Plain string equality, no similarity score.
/// 2. Low-confidence reads are [MatchOutcome.unreadable], NEVER [MatchOutcome.conflict].
MatchEvaluation evaluateMatch({
  required String expectedBottle,
  required String expectedLabel,
  required ReadingInput reading,
  double minConfidence = 0.70,
}) {
  if ((reading.error != null && reading.error!.isNotEmpty) ||
      reading.bottleCode == null ||
      reading.bottleCode!.isEmpty ||
      reading.labelCode == null ||
      reading.labelCode!.isEmpty) {
    return const MatchEvaluation(outcome: MatchOutcome.incomplete);
  }

  if (reading.confidence < minConfidence) {
    return const MatchEvaluation(
      outcome: MatchOutcome.unreadable,
      checkResult: CheckResult.unreadable,
    );
  }

  final isExactMatch = expectedBottle == reading.bottleCode &&
      expectedLabel == reading.labelCode;
  return isExactMatch
      ? const MatchEvaluation(
          outcome: MatchOutcome.match,
          checkResult: CheckResult.match,
        )
      : const MatchEvaluation(
          outcome: MatchOutcome.conflict,
          checkResult: CheckResult.conflict,
        );
}

/// Finds other samples in the same batch whose expected bottle or label code
/// appeared in a conflicting scan on [sourceSampleId].
List<CrossLinkTarget> findCrossLinkTargets({
  required String sourceSampleId,
  required String? seenBottle,
  required String? seenLabel,
  required List<({String id, String bottleCode, String labelCode})> batchSamples,
}) {
  final targets = <CrossLinkTarget>[];
  for (final sample in batchSamples) {
    if (sample.id == sourceSampleId) continue;
    if (seenLabel != null && sample.labelCode == seenLabel) {
      targets.add(CrossLinkTarget(
        targetSampleId: sample.id,
        targetBottleCode: sample.bottleCode,
        matchedCode: seenLabel,
      ));
    } else if (seenBottle != null && sample.bottleCode == seenBottle) {
      targets.add(CrossLinkTarget(
        targetSampleId: sample.id,
        targetBottleCode: sample.bottleCode,
        matchedCode: seenBottle,
      ));
    }
  }
  return targets;
}
