/// Core domain enums and immutable value objects for JalSaakshi.
library;

enum SamplePhase {
  collection('collection'),
  handover('handover');

  const SamplePhase(this.wire);
  final String wire;

  static SamplePhase fromWire(String value) => SamplePhase.values.firstWhere(
        (e) => e.wire == value,
        orElse: () => throw ArgumentError('Unknown SamplePhase: $value'),
      );
}

enum GateClass {
  good('good'),
  blurry('blurry'),
  glare('glare'),
  labelMissing('label_missing');

  const GateClass(this.wire);
  final String wire;

  static GateClass fromWire(String value) => GateClass.values.firstWhere(
        (e) => e.wire == value,
        orElse: () => throw ArgumentError('Unknown GateClass: $value'),
      );
}

enum CheckResult {
  match('match'),
  conflict('conflict'),
  unreadable('unreadable');

  const CheckResult(this.wire);
  final String wire;

  static CheckResult fromWire(String value) => CheckResult.values.firstWhere(
        (e) => e.wire == value,
        orElse: () => throw ArgumentError('Unknown CheckResult: $value'),
      );
}

enum SampleState {
  pending('pending'),
  retakeNeeded('retake_needed'),
  unreadable('unreadable'),
  collected('collected'),
  conflict('conflict'),
  handoverMatched('handover_matched'),
  referred('referred'),
  resolved('resolved');

  const SampleState(this.wire);
  final String wire;
}

enum BatchState {
  collecting('collecting'),
  ready('ready'),
  locked('locked'),
  needsAttention('needs_attention');

  const BatchState(this.wire);
  final String wire;
}

enum DecisionScope {
  batch('batch'),
  sample('sample');

  const DecisionScope(this.wire);
  final String wire;

  static DecisionScope fromWire(String value) => DecisionScope.values.firstWhere(
        (e) => e.wire == value,
        orElse: () => throw ArgumentError('Unknown DecisionScope: $value'),
      );
}

enum DecisionKind {
  accept('accept'),
  recollect('recollect'),
  escalate('escalate'),
  reopen('reopen');

  const DecisionKind(this.wire);
  final String wire;

  static DecisionKind fromWire(String value) => DecisionKind.values.firstWhere(
        (e) => e.wire == value,
        orElse: () => throw ArgumentError('Unknown DecisionKind: $value'),
      );
}
