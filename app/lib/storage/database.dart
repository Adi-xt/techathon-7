import 'package:drift/drift.dart';

import 'connection_stub.dart'
    if (dart.library.io) 'connection_native.dart'
    if (dart.library.js_interop) 'connection_web.dart';

part 'database.g.dart';

/// One job sheet. Locked when sent for review, which freezes new captures.
@DataClassName('BatchRow')
class Batches extends Table {
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get code => text()();
  TextColumn get protocolId => text().named('protocol_id')();
  IntColumn get protocolVersion =>
      integer().named('protocol_version').withDefault(const Constant(1))();
  IntColumn get createdAt => integer().named('created_at')();
  IntColumn get lockedAt => integer().named('locked_at').nullable()();
  BoolColumn get demo => boolean().withDefault(const Constant(false))();
  TextColumn get deviceId => text().named('device_id')();

  @override
  Set<Column> get primaryKey => {id};
}

/// One bottle. Expected pair (bottleCode, labelCode) lives here and is immutable
/// after the first capture.
class Samples extends Table {
  TextColumn get id => text()();
  TextColumn get batchId =>
      text().named('batch_id').references(Batches, #id)();
  TextColumn get sourceLabel => text().named('source_label')();
  TextColumn get bottleCode => text().named('bottle_code')();
  TextColumn get labelCode => text().named('label_code')();
  IntColumn get position => integer()();
  IntColumn get closedAt => integer().named('closed_at').nullable()();

  @override
  Set<Column> get primaryKey => {id};

  @override
  List<Set<Column>> get uniqueKeys => [
        {batchId, bottleCode},
        {batchId, labelCode},
      ];
}

/// One photograph. Append-only evidence; supersededBy points to replacement.
class Captures extends Table {
  TextColumn get id => text()();
  TextColumn get sampleId =>
      text().named('sample_id').references(Samples, #id)();
  TextColumn get phase => text()();
  TextColumn get photoPath => text().named('photo_path')();
  TextColumn get photoSha256 => text().named('photo_sha256')();
  IntColumn get width => integer()();
  IntColumn get height => integer()();
  RealColumn get sharpness => real()();
  TextColumn get gateClass => text().named('gate_class')();
  RealColumn get gateConfidence => real().named('gate_confidence')();
  TextColumn get gateReason =>
      text().named('gate_reason').withDefault(const Constant(''))();
  IntColumn get takenAt => integer().named('taken_at')();
  TextColumn get supersededBy => text().named('superseded_by').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// What the reader extracted from a capture. Kept even when it fails.
class Readings extends Table {
  TextColumn get id => text()();
  TextColumn get captureId =>
      text().named('capture_id').references(Captures, #id)();
  TextColumn get engine => text()();
  TextColumn get engineVersion => text().named('engine_version')();
  TextColumn get rawText => text().named('raw_text')();
  TextColumn get bottleCode => text().named('bottle_code').nullable()();
  TextColumn get labelCode => text().named('label_code').nullable()();
  RealColumn get confidence => real()();
  IntColumn get durationMs => integer().named('duration_ms')();
  TextColumn get error => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Comparison result naming the exact reading and capture that produced it.
class Checks extends Table {
  TextColumn get id => text()();
  TextColumn get sampleId =>
      text().named('sample_id').references(Samples, #id)();
  TextColumn get phase => text()();
  TextColumn get expectedBottle => text().named('expected_bottle')();
  TextColumn get expectedLabel => text().named('expected_label')();
  TextColumn get seenBottle => text().named('seen_bottle').nullable()();
  TextColumn get seenLabel => text().named('seen_label').nullable()();
  TextColumn get result => text()();
  TextColumn get readingId =>
      text().named('reading_id').references(Readings, #id)();
  TextColumn get captureId =>
      text().named('capture_id').references(Captures, #id)();
  TextColumn get ruleVersion => text().named('rule_version')();
  IntColumn get createdAt => integer().named('created_at')();
  TextColumn get supersededBy => text().named('superseded_by').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A human judgement: accept, recollect, escalate, reopen.
class Decisions extends Table {
  TextColumn get id => text()();
  TextColumn get scope => text()();
  TextColumn get batchId =>
      text().named('batch_id').references(Batches, #id)();
  TextColumn get sampleId =>
      text().named('sample_id').nullable().references(Samples, #id)();
  TextColumn get kind => text()();
  TextColumn get actor => text()();
  TextColumn get reason => text()();
  IntColumn get createdAt => integer().named('created_at')();
  TextColumn get supersedesId => text().named('supersedes_id').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

/// Append-only activity log (field notes, referrals, cross-links, events).
class Events extends Table {
  TextColumn get id => text()();
  TextColumn get batchId =>
      text().named('batch_id').references(Batches, #id)();
  TextColumn get sampleId =>
      text().named('sample_id').nullable().references(Samples, #id)();
  TextColumn get kind => text()();
  TextColumn get payloadJson => text().named('payload_json')();
  IntColumn get at => integer()();
  IntColumn get durationMs => integer().named('duration_ms').nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

@DriftDatabase(
  tables: [
    Batches,
    Samples,
    Captures,
    Readings,
    Checks,
    Decisions,
    Events,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? openConnection());

  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _createCustomConstraints();
        },
        onUpgrade: (Migrator m, int from, int to) async {
          if (from < 2) {
            await m.addColumn(batches, batches.protocolVersion);
            await m.addColumn(captures, captures.gateReason);
            await _createCustomConstraints();
          }
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
        },
      );

  Future<void> _createCustomConstraints() async {
    // At most one current check per (sample_id, phase) where superseded_by IS NULL.
    await customStatement(
      'CREATE UNIQUE INDEX IF NOT EXISTS idx_current_check_per_phase '
      'ON checks (sample_id, phase) WHERE superseded_by IS NULL;',
    );
    // Prevent modifying expected bottle_code or label_code after first capture exists.
    await customStatement(
      'CREATE TRIGGER IF NOT EXISTS trg_immutable_expected_pair '
      'BEFORE UPDATE OF bottle_code, label_code ON samples '
      'WHEN EXISTS (SELECT 1 FROM captures WHERE sample_id = OLD.id) '
      'BEGIN '
      "  SELECT RAISE(ABORT, 'Expected pair is immutable after first capture.'); "
      'END;',
    );
  }
}
