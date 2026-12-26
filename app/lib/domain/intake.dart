import 'protocol.dart';

class JobSheetRow {
  const JobSheetRow({
    required this.source,
    required this.bottleCode,
    required this.labelCode,
    this.extraFields = const {},
  });

  final String source;
  final String bottleCode;
  final String labelCode;
  final Map<String, String> extraFields;

  factory JobSheetRow.fromJson(Map<String, dynamic> json) {
    final rawSource = (json['source'] ?? json['sourceLabel'] ?? '').toString();
    final rawBottle = (json['b'] ?? json['bottleCode'] ?? '').toString();
    final rawLabel = (json['s'] ?? json['labelCode'] ?? '').toString();
    final extras = <String, String>{};
    for (final entry in json.entries) {
      if (!const {
        'source',
        'sourceLabel',
        'b',
        'bottleCode',
        's',
        'labelCode',
      }.contains(entry.key)) {
        extras[entry.key] = entry.value?.toString() ?? '';
      }
    }
    return JobSheetRow(
      source: rawSource.trim(),
      bottleCode: normCode(rawBottle),
      labelCode: normCode(rawLabel),
      extraFields: extras,
    );
  }
}

class IntakeValidationException implements Exception {
  const IntakeValidationException(this.message);
  final String message;

  @override
  String toString() => message;
}

/// Normalizes printed codes like "b 17" or "s101" into "B-17" / "S-101".
String normCode(String value) {
  final trimmed = value.trim().toUpperCase();
  return trimmed.replaceFirstMapped(
    RegExp(r'^([BS])[ -]?(\d+)$'),
    (m) => '${m[1]}-${m[2]}',
  );
}

/// Validates batch name (1-65 chars).
String validateBatchName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty || trimmed.length > 65) {
    throw const IntakeValidationException(
      'Give the batch a name (1-65 characters).',
    );
  }
  return trimmed;
}

/// Validates a job sheet against the active [TaskPack].
void validateJobSheet(
  List<JobSheetRow> rows, {
  TaskPack pack = TaskPack.defaultTwoCode,
}) {
  if (rows.isEmpty || rows.length > pack.maxSamples) {
    throw IntakeValidationException(
      'Use 1-${pack.maxSamples} samples per batch.',
    );
  }

  final bottleRegex = RegExp(pack.bottleCodePattern);
  final labelRegex = RegExp(pack.labelCodePattern);

  final seenBottles = <String>{};
  final seenLabels = <String>{};

  for (final row in rows) {
    if (pack.requiredSampleFields.contains('source')) {
      if (row.source.trim().isEmpty || row.source.length > 70) {
        throw const IntakeValidationException(
          'Enter a source for every sample.',
        );
      }
    }
    for (final field in pack.requiredSampleFields) {
      if (field == 'source' || field == 'bottleCode' || field == 'labelCode') {
        continue;
      }
      final val = row.extraFields[field]?.trim() ?? '';
      if (val.isEmpty) {
        throw IntakeValidationException(
          'Missing required field "$field" for sample ${row.bottleCode}.',
        );
      }
    }

    if (!bottleRegex.hasMatch(row.bottleCode) ||
        !labelRegex.hasMatch(row.labelCode)) {
      throw const IntakeValidationException(
        'Use printed IDs like B-17 and S-101.',
      );
    }

    if (!seenBottles.add(row.bottleCode)) {
      throw IntakeValidationException(
        'Duplicate bottle ID ${row.bottleCode}. Give each bottle a unique code.',
      );
    }
    if (!seenLabels.add(row.labelCode)) {
      throw IntakeValidationException(
        'Duplicate label ID ${row.labelCode}. Give each label a unique code.',
      );
    }
  }
}
