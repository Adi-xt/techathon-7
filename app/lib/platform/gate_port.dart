import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../domain/models.dart';

class GateResult {
  const GateResult({
    required this.gateClass,
    required this.confidence,
    required this.reason,
    required this.width,
    required this.height,
    required this.sharpness,
  });

  final GateClass gateClass;
  final double confidence;
  final String reason;
  final int width;
  final int height;
  final double sharpness;
}

/// Interface for the 4-class photo gate (§7, §8).
/// Can be backed by [LocalPhotoGate] or a TFLite MobileNetV3/EfficientNet model.
abstract class PhotoGatePort {
  Future<GateResult> evaluate(Uint8List photoBytes);
}

/// On-device deterministic 4-class photo gate:
/// - `blurry`: Laplacian variance below threshold or resolution < 120px
/// - `glare`: blown-out specular reflection wiping out text edges in label zone
/// - `label_missing`: missing text/edge structure in either upper or lower label band
/// - `good`: sharp, low glare, both label bands present
class LocalPhotoGate implements PhotoGatePort {
  const LocalPhotoGate({
    this.minSharpness = 20.0,
    this.maxGlareRatio = 0.55,
    this.minBandEdgeRatio = 0.015,
  });

  final double minSharpness;
  final double maxGlareRatio;
  final double minBandEdgeRatio;

  @override
  Future<GateResult> evaluate(Uint8List photoBytes) async {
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

    final w = decoded.width;
    final h = decoded.height;
    if (math.min(w, h) < 120) {
      return GateResult(
        gateClass: GateClass.blurry,
        confidence: 0.98,
        reason: 'Image too small ($w×$h). Move closer and retake.',
        width: w,
        height: h,
        sharpness: 0,
      );
    }

    final work = math.max(w, h) > 640
        ? img.copyResize(
            decoded,
            width: w >= h ? 640 : null,
            height: h > w ? 640 : null,
          )
        : decoded;
    final ww = work.width;
    final wh = work.height;

    double lapSum = 0;
    int lapCount = 0;
    int glarePixels = 0;
    int centerPixels = 0;
    int upperEdges = 0;
    int upperTotal = 0;
    int lowerEdges = 0;
    int lowerTotal = 0;

    // Interior label zones (avoiding bottle outer silhouette edges)
    final cx0 = (ww * 0.25).round();
    final cx1 = (ww * 0.75).round();
    final upY0 = (wh * 0.30).round();
    final upY1 = (wh * 0.50).round();
    final loY0 = (wh * 0.60).round();
    final loY1 = (wh * 0.80).round();

    int lumAt(int x, int y) {
      final p = work.getPixel(x, y);
      return ((p.r * 299 + p.g * 587 + p.b * 114) / 1000).round();
    }

    for (var y = 2; y < wh - 2; y += 2) {
      for (var x = 2; x < ww - 2; x += 2) {
        final c = lumAt(x, y);
        final lap = (4 * c -
                lumAt(x - 1, y) -
                lumAt(x + 1, y) -
                lumAt(x, y - 1) -
                lumAt(x, y + 1))
            .toDouble();
        lapSum += lap * lap;
        lapCount++;

        if (x >= cx0 && x <= cx1 && y >= upY0 && y <= loY1) {
          centerPixels++;
          final p = work.getPixel(x, y);
          final maxC = math.max(p.r, math.max(p.g, p.b));
          final minC = math.min(p.r, math.min(p.g, p.b));
          final sat = maxC - minC;
          if (c >= 250 && sat < 10) {
            glarePixels++;
          }

          final isEdge = lap.abs() > 40;
          if (y >= upY0 && y <= upY1) {
            upperTotal++;
            if (isEdge) upperEdges++;
          } else if (y >= loY0 && y <= loY1) {
            lowerTotal++;
            if (isEdge) lowerEdges++;
          }
        }
      }
    }

    final sharpness = lapSum / math.max(1, lapCount);
    final glareRatio = glarePixels / math.max(1, centerPixels);
    final upperEdgeRatio = upperEdges / math.max(1, upperTotal);
    final lowerEdgeRatio = lowerEdges / math.max(1, lowerTotal);

    if (sharpness < minSharpness) {
      return GateResult(
        gateClass: GateClass.blurry,
        confidence: 0.92,
        reason: 'Image too soft. Hold steady and focus on both codes.',
        width: w,
        height: h,
        sharpness: sharpness,
      );
    }

    // Glare: blown-out specular area wiping out text edges in the label zone
    if (glareRatio > maxGlareRatio &&
        (upperEdgeRatio < minBandEdgeRatio || lowerEdgeRatio < minBandEdgeRatio)) {
      return GateResult(
        gateClass: GateClass.glare,
        confidence: 0.88,
        reason: 'Glare over the label. Move out of direct sun and retake.',
        width: w,
        height: h,
        sharpness: sharpness,
      );
    }

    if (upperEdgeRatio < minBandEdgeRatio || lowerEdgeRatio < minBandEdgeRatio) {
      return GateResult(
        gateClass: GateClass.labelMissing,
        confidence: 0.86,
        reason:
            'Only one code or blank area detected. Frame both B- and S- labels.',
        width: w,
        height: h,
        sharpness: sharpness,
      );
    }

    return GateResult(
      gateClass: GateClass.good,
      confidence: 0.94,
      reason: 'Both labels sharp and legible.',
      width: w,
      height: h,
      sharpness: sharpness,
    );
  }
}
