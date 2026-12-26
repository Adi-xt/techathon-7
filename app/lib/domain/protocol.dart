import 'dart:convert';

/// Protocol configuration loaded as data (Stage 10: Task-agnostic engine).
class TaskPack {
  const TaskPack({
    required this.id,
    required this.version,
    required this.name,
    required this.phases,
    required this.maxSamples,
    required this.requiredSampleFields,
    required this.bottleCodePattern,
    required this.labelCodePattern,
    required this.minReaderConfidence,
    required this.requireExactPair,
  });

  final String id;
  final int version;
  final String name;
  final List<String> phases;
  final int maxSamples;
  final List<String> requiredSampleFields;
  final String bottleCodePattern;
  final String labelCodePattern;
  final double minReaderConfidence;
  final bool requireExactPair;

  static const TaskPack defaultTwoCode = TaskPack(
    id: 'two_code_handover',
    version: 1,
    name: 'Two-code handover v1',
    phases: ['collection', 'handover'],
    maxSamples: 12,
    requiredSampleFields: ['source', 'bottleCode', 'labelCode'],
    bottleCodePattern: r'^B-\d{1,8}$',
    labelCodePattern: r'^S-\d{1,8}$',
    minReaderConfidence: 0.70,
    requireExactPair: true,
  );

  factory TaskPack.fromJson(Map<String, dynamic> json) {
    final phases = (json['phases'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const ['collection', 'handover'];
    final requiredFields = (json['requiredSampleFields'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const ['source', 'bottleCode', 'labelCode'];

    if (phases.isEmpty) {
      throw const FormatException('TaskPack must define at least one phase.');
    }
    return TaskPack(
      id: json['id'] as String? ?? 'custom_pack',
      version: json['version'] as int? ?? 1,
      name: json['name'] as String? ?? 'Custom handover protocol',
      phases: phases,
      maxSamples: json['maxSamples'] as int? ?? 12,
      requiredSampleFields: requiredFields,
      bottleCodePattern:
          json['bottleCodePattern'] as String? ?? r'^B-\d{1,8}$',
      labelCodePattern:
          json['labelCodePattern'] as String? ?? r'^S-\d{1,8}$',
      minReaderConfidence:
          (json['minReaderConfidence'] as num?)?.toDouble() ?? 0.70,
      requireExactPair: json['requireExactPair'] as bool? ?? true,
    );
  }

  static TaskPack parseJsonString(String raw) {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException('TaskPack JSON must be an object.');
    }
    return TaskPack.fromJson(decoded);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'version': version,
        'name': name,
        'phases': phases,
        'maxSamples': maxSamples,
        'requiredSampleFields': requiredSampleFields,
        'bottleCodePattern': bottleCodePattern,
        'labelCodePattern': labelCodePattern,
        'minReaderConfidence': minReaderConfidence,
        'requireExactPair': requireExactPair,
      };
}
