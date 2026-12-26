import 'models.dart';

class CaptureSummary {
  const CaptureSummary({
    required this.id,
    required this.phase,
    required this.gateClass,
    required this.takenAt,
    this.supersededBy,
  });

  final String id;
  final SamplePhase phase;
  final GateClass gateClass;
  final int takenAt;
  final String? supersededBy;
}

class CheckSummary {
  const CheckSummary({
    required this.id,
    required this.phase,
    required this.result,
    required this.createdAt,
    this.supersededBy,
  });

  final String id;
  final SamplePhase phase;
  final CheckResult result;
  final int createdAt;
  final String? supersededBy;
}

class DecisionSummary {
  const DecisionSummary({
    required this.id,
    required this.scope,
    required this.kind,
    required this.createdAt,
    this.supersedesId,
  });

  final String id;
  final DecisionScope scope;
  final DecisionKind kind;
  final int createdAt;
  final String? supersedesId;
}

class SampleHistory {
  const SampleHistory({
    required this.captures,
    required this.checks,
    required this.decisions,
    this.latestReferralAt,
  });

  final List<CaptureSummary> captures;
  final List<CheckSummary> checks;
  final List<DecisionSummary> decisions;
  final int? latestReferralAt;
}

/// Derives a sample's current state purely from its append-only history (§6).
SampleState deriveSampleState(SampleHistory history) {
  final currentDecision = _currentSampleDecision(history.decisions);
  if (currentDecision != null && currentDecision.kind != DecisionKind.reopen) {
    return SampleState.resolved;
  }

  final lastReopenAt = currentDecision?.kind == DecisionKind.reopen
      ? currentDecision!.createdAt
      : -1;

  if (history.latestReferralAt != null &&
      history.latestReferralAt! > lastReopenAt) {
    return SampleState.referred;
  }

  // Determine current phase: handover if any handover capture/check exists,
  // otherwise collection.
  final hasHandover = history.captures
          .any((c) => c.phase == SamplePhase.handover) ||
      history.checks.any((c) => c.phase == SamplePhase.handover);
  final currentPhase =
      hasHandover ? SamplePhase.handover : SamplePhase.collection;

  final phaseCaptures = history.captures
      .where((c) => c.phase == currentPhase)
      .toList()
    ..sort((a, b) => a.takenAt.compareTo(b.takenAt));

  final currentCheck = history.checks
      .where((c) => c.phase == currentPhase && c.supersededBy == null)
      .cast<CheckSummary?>()
      .firstOrNull;

  if (phaseCaptures.isEmpty && currentCheck == null) {
    return SampleState.pending;
  }

  if (currentCheck != null) {
    switch (currentCheck.result) {
      case CheckResult.conflict:
        return SampleState.conflict;
      case CheckResult.unreadable:
        return SampleState.unreadable;
      case CheckResult.match:
        return currentPhase == SamplePhase.handover
            ? SampleState.handoverMatched
            : SampleState.collected;
    }
  }

  // No current check for this phase; check if last capture was gate-rejected
  // or reader failed to produce a check.
  if (phaseCaptures.isNotEmpty) {
    final lastCapture = phaseCaptures.last;
    if (lastCapture.gateClass != GateClass.good ||
        lastCapture.supersededBy == null) {
      return SampleState.retakeNeeded;
    }
  }

  return SampleState.pending;
}

DecisionSummary? _currentSampleDecision(List<DecisionSummary> decisions) {
  final sampleDecisions = decisions
      .where((d) => d.scope == DecisionScope.sample)
      .toList()
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  if (sampleDecisions.isEmpty) return null;

  final supersededIds = sampleDecisions
      .map((d) => d.supersedesId)
      .whereType<String>()
      .toSet();
  final active = sampleDecisions
      .where((d) => !supersededIds.contains(d.id))
      .toList();
  return active.isEmpty ? sampleDecisions.last : active.last;
}

/// Counts open conflicts across samples (a sample whose current derived state
/// is [SampleState.conflict]).
int countOpenConflicts(List<SampleState> sampleStates) =>
    sampleStates.where((s) => s == SampleState.conflict).length;

/// Whether "Accept documentation" is allowed for the batch (§7, §11).
bool canAcceptBatch(List<SampleState> sampleStates) {
  if (sampleStates.isEmpty) return false;
  return sampleStates.every(
    (s) =>
        s == SampleState.handoverMatched ||
        s == SampleState.resolved,
  );
}

/// Derives the overall batch state from its samples and lock status (§6).
BatchState deriveBatchState(
  List<SampleState> sampleStates, {
  required bool isLocked,
  bool hasOpenReopen = false,
}) {
  if (sampleStates.any(
    (s) =>
        s == SampleState.conflict ||
        s == SampleState.referred ||
        s == SampleState.unreadable ||
        s == SampleState.retakeNeeded,
  )) {
    return BatchState.needsAttention;
  }

  if (isLocked && hasOpenReopen) {
    // Re-opening a sample inside a locked batch moves batch to needs_attention
    // until that sample settles again.
    final allSettled = sampleStates.every(
      (s) => s == SampleState.handoverMatched || s == SampleState.resolved,
    );
    if (!allSettled) {
      return BatchState.needsAttention;
    }
  }

  if (isLocked) return BatchState.locked;

  if (sampleStates.isNotEmpty &&
      sampleStates.every(
        (s) =>
            s == SampleState.collected ||
            s == SampleState.handoverMatched ||
            s == SampleState.resolved,
      )) {
    return BatchState.ready;
  }

  return BatchState.collecting;
}
