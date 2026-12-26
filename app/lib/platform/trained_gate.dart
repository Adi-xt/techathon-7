import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../domain/models.dart';
import 'gate_port.dart';
import 'mlp_inference.dart';

/// Trained 4-class Photo Gate neural network (`PhotoGateMLP-v1`) loaded from
/// `assets/models/photo_gate_model.json`, with calibrated `goodThreshold`
/// to minimize false-accepts.
class TrainedPhotoGate implements PhotoGatePort {
  TrainedPhotoGate({
    MlpModel? model,
    double goodThreshold = 0.75,
    PhotoGatePort? fallback,
  })  : _model = model,
        _goodThreshold = goodThreshold,
        _fallback = fallback ?? const LocalPhotoGate();

  MlpModel? _model;
  double _goodThreshold;
  final PhotoGatePort _fallback;

  bool get isLoaded => _model != null;
  String get modelName => _model?.modelName ?? 'LocalPhotoGate-heuristic';

  void loadFromJsonString(String jsonStr) {
    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    _model = MlpModel.fromJson(map);
    _goodThreshold = (map['goodThreshold'] as num?)?.toDouble() ?? 0.75;
  }

  @override
  Future<GateResult> evaluate(Uint8List photoBytes) async {
    final model = _model;
    if (model == null) {
      return _fallback.evaluate(photoBytes);
    }

    final decoded = img.decodeImage(photoBytes);
    if (decoded == null) {
      return const GateResult(
        gateClass: GateClass.blurry,
        confidence: 0.99,
        reason: 'Could not decode image. Please retake.',
        width: 0,
        height: 0,
        sharpness: 0,
      );
    }

    final origW = decoded.width;
    final origH = decoded.height;
    if (math.min(origW, origH) < 120) {
      return GateResult(
        gateClass: GateClass.blurry,
        confidence: 0.98,
        reason: 'Image too small ($origW×$origH). Move closer and retake.',
        width: origW,
        height: origH,
        sharpness: 0,
      );
    }

    final extracted = extractFeatures(decoded);
    final probs = model.predictProba(extracted.features);

    // Threshold tuning (§8): require P(good) >= _goodThreshold
    int predIdx;
    if (probs[0] >= _goodThreshold) {
      predIdx = 0;
    } else {
      predIdx = 1;
      for (var i = 2; i < probs.length; i++) {
        if (probs[i] > probs[predIdx]) predIdx = i;
      }
    }

    final cls = GateClass.fromWire(model.classes[predIdx]);
    final conf = probs[predIdx];

    final reason = switch (cls) {
      GateClass.good => 'Both labels sharp and legible.',
      GateClass.blurry => 'Image too soft. Hold steady and focus on both codes.',
      GateClass.glare =>
        'Glare over the label. Move out of direct sun and retake.',
      GateClass.labelMissing =>
        'Only one code or covered label detected. Frame both B- and S- labels.',
    };

    return GateResult(
      gateClass: cls,
      confidence: conf,
      reason: reason,
      width: origW,
      height: origH,
      sharpness: extracted.sharpness,
    );
  }

  /// Extracts the exact 16 features matching `tool/ml/train_gate.py`.
  static ({List<double> features, double sharpness}) extractFeatures(
    img.Image decoded,
  ) {
    final work = img.copyResize(
      decoded,
      width: 224,
      height: 224,
      interpolation: img.Interpolation.linear,
    );

    const w = 224;
    const h = 224;
    final lum = Int32List(w * h);
    final sat = Int32List(w * h);

    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final p = work.getPixel(x, y);
        final r = p.r.toInt();
        final g = p.g.toInt();
        final b = p.b.toInt();
        final idx = y * w + x;
        lum[idx] = (r * 299 + g * 587 + b * 114) ~/ 1000;
        final maxC = math.max(r, math.max(g, b));
        final minC = math.min(r, math.min(g, b));
        sat[idx] = maxC - minC;
      }
    }

    final lapFull = Float64List(w * h);
    double globalLapSq = 0;
    int globalCount = 0;

    for (var y = 1; y < h - 1; y++) {
      for (var x = 1; x < w - 1; x++) {
        final idx = y * w + x;
        final lap = (4 * lum[idx] -
                lum[idx - 1] -
                lum[idx + 1] -
                lum[idx - w] -
                lum[idx + w])
            .toDouble();
        lapFull[idx] = lap;
        globalLapSq += lap * lap;
        globalCount++;
      }
    }

    final globalMeanLapSq = globalLapSq / globalCount;
    final logLapGlobal = math.log(1.0 + globalMeanLapSq);

    List<double> zoneStats(int y0, int y1, int x0, int x1) {
      double lapSq = 0;
      int edge25 = 0;
      int edge50 = 0;
      int glare = 0;
      double lumSum = 0;
      int n = 0;

      for (var y = y0; y < y1; y++) {
        for (var x = x0; x < x1; x++) {
          final idx = y * w + x;
          final l = lapFull[idx];
          lapSq += l * l;
          final al = l.abs();
          if (al > 25.0) edge25++;
          if (al > 50.0) edge50++;
          final lv = lum[idx];
          if (lv >= 245 && sat[idx] < 15) glare++;
          lumSum += lv;
          n++;
        }
      }

      final meanLum = lumSum / n;
      double varLum = 0;
      int darkCount = 0;
      for (var y = y0; y < y1; y++) {
        for (var x = x0; x < x1; x++) {
          final lv = lum[y * w + x].toDouble();
          final d = lv - meanLum;
          varLum += d * d;
          if (lv < meanLum - 30.0) darkCount++;
        }
      }

      double maxBlk = 0.0;
      for (var by = y0; by <= y1 - 16; by += 16) {
        for (var bx = x0; bx <= x1 - 16; bx += 16) {
          double bSum = 0;
          for (var yy = by; yy < by + 16; yy++) {
            for (var xx = bx; xx < bx + 16; xx++) {
              bSum += lum[yy * w + xx];
            }
          }
          final bMean = (bSum / 256.0) / 255.0;
          if (bMean > maxBlk) maxBlk = bMean;
        }
      }

      return [
        math.log(1.0 + lapSq / n),
        edge25 / n,
        edge50 / n,
        glare / n,
        maxBlk,
        math.sqrt(varLum / n) / 255.0,
        darkCount / n,
      ];
    }

    final up = zoneStats(56, 114, 40, 184);
    final lo = zoneStats(124, 186, 40, 184);

    return (
      sharpness: globalMeanLapSq,
      features: [
        logLapGlobal,
        up[0],
        lo[0],
        up[1],
        lo[1],
        up[2],
        lo[2],
        up[3],
        lo[3],
        up[4],
        lo[4],
        up[5],
        lo[5],
        up[6],
        lo[6],
        (up[5] - lo[5]).abs(),
      ],
    );
  }
}
