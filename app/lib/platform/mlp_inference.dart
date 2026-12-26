import 'dart:math' as math;

/// Pure-Dart multi-layer perceptron (MLP) inference engine matching scikit-learn's
/// `StandardScaler` + `MLPClassifier(activation='relu')`.
class MlpModel {
  const MlpModel({
    required this.modelName,
    required this.classes,
    required this.coefs,
    required this.intercepts,
    this.scalerMean,
    this.scalerScale,
  });

  final String modelName;
  final List<String> classes;
  final List<List<List<double>>> coefs;
  final List<List<double>> intercepts;
  final List<double>? scalerMean;
  final List<double>? scalerScale;

  factory MlpModel.fromJson(Map<String, dynamic> json) {
    final coefs = (json['coefs'] as List<dynamic>)
        .map((layer) => (layer as List<dynamic>)
            .map((row) =>
                (row as List<dynamic>).map((v) => (v as num).toDouble()).toList())
            .toList())
        .toList();
    final intercepts = (json['intercepts'] as List<dynamic>)
        .map((b) =>
            (b as List<dynamic>).map((v) => (v as num).toDouble()).toList())
        .toList();
    final mean = (json['scalerMean'] as List<dynamic>?)
        ?.map((v) => (v as num).toDouble())
        .toList();
    final scale = (json['scalerScale'] as List<dynamic>?)
        ?.map((v) => (v as num).toDouble())
        .toList();

    return MlpModel(
      modelName: json['modelName'] as String? ?? 'MLP',
      classes: (json['classes'] as List<dynamic>).map((e) => e.toString()).toList(),
      coefs: coefs,
      intercepts: intercepts,
      scalerMean: mean,
      scalerScale: scale,
    );
  }

  /// Runs forward pass and returns softmax probabilities over [classes].
  List<double> predictProba(List<double> input) {
    var x = List<double>.from(input);
    if (scalerMean != null && scalerScale != null) {
      for (var i = 0; i < x.length; i++) {
        final s = scalerScale![i] == 0 ? 1.0 : scalerScale![i];
        x[i] = (x[i] - scalerMean![i]) / s;
      }
    }

    for (var l = 0; l < coefs.length; l++) {
      final w = coefs[l];
      final b = intercepts[l];
      final outLen = b.length;
      final out = List<double>.filled(outLen, 0.0);

      for (var j = 0; j < outLen; j++) {
        var sum = b[j];
        for (var i = 0; i < x.length; i++) {
          sum += x[i] * w[i][j];
        }
        // ReLU on hidden layers, raw logits on final layer
        out[j] = (l < coefs.length - 1) ? math.max(0.0, sum) : sum;
      }
      x = out;
    }

    return _softmax(x);
  }

  List<double> _softmax(List<double> logits) {
    final maxLogit = logits.reduce(math.max);
    final exps = logits.map((v) => math.exp(v - maxLogit)).toList();
    final sum = exps.reduce((a, b) => a + b);
    return exps.map((e) => e / sum).toList();
  }
}
