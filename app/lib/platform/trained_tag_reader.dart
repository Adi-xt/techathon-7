import 'dart:collection';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'mlp_inference.dart';
import 'reader_port.dart';

/// Trained 13-class Tag Character Neural Recognizer (`TagCharMLP-v2-Real`)
/// loaded from `assets/models/tag_ocr_model.json`.
///
/// Uses 2D connected-component segmentation + vertical valley splitting for
/// touching characters, and enforces a per-character confidence floor so
/// uncertain glyphs become `unreadable` rather than invented digits.
class TrainedTagReader implements CodeReaderPort {
  TrainedTagReader({
    MlpModel? model,
    this.minCharConfidence = 0.85,
  }) : _model = model;

  MlpModel? _model;
  final double minCharConfidence;
  int _charW = 16;
  int _charH = 24;

  bool get isLoaded => _model != null;
  String get modelName => _model?.modelName ?? 'TagCharMLP-unloaded';

  void loadFromJsonString(String jsonStr) {
    final map = jsonDecode(jsonStr) as Map<String, dynamic>;
    _model = MlpModel.fromJson(map);
    _charW = map['charWidth'] as int? ?? 16;
    _charH = map['charHeight'] as int? ?? 24;
  }

  @override
  Future<CodeReadResult> readCodes(
    Uint8List photoBytes, {
    bool highResRetry = false,
  }) async {
    final sw = Stopwatch()..start();
    final model = _model;
    if (model == null) {
      sw.stop();
      return CodeReadResult(
        confidence: 0.0,
        rawText: '',
        durationMs: sw.elapsedMilliseconds,
        engine: 'tag_char_mlp',
        engineVersion: '2.0',
        error: 'Tag OCR model not loaded.',
      );
    }

    final decoded = img.decodeImage(photoBytes);
    if (decoded == null) {
      sw.stop();
      return CodeReadResult(
        confidence: 0.0,
        rawText: '',
        durationMs: sw.elapsedMilliseconds,
        engine: model.modelName,
        engineVersion: '2.0',
        error: 'Could not decode image.',
      );
    }

    final work = decoded.width != 448
        ? img.copyResize(
            decoded,
            width: 448,
            height: (448 * decoded.height / decoded.width).round(),
            interpolation: img.Interpolation.linear,
          )
        : decoded;
    final w = work.width;
    final h = work.height;

    final lum = Float64List(w * h);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final p = work.getPixel(x, y);
        lum[y * w + x] = (p.r * 299 + p.g * 587 + p.b * 114) / 1000.0;
      }
    }

    // Try default threshold factor, and retry once with sharper ink factor if incomplete
    final factors = highResRetry ? [0.40, 0.34] : [0.48, 0.38];
    CodeReadResult? bestResult;

    for (final factor in factors) {
      final upper = _readZone(
        model,
        lum,
        w,
        h,
        x0: (w * 0.18).round(),
        x1: (w * 0.82).round(),
        y0: (h * 0.25).round(),
        y1: (h * 0.52).round(),
        threshFactor: factor,
      );
      final lower = _readZone(
        model,
        lum,
        w,
        h,
        x0: (w * 0.18).round(),
        x1: (w * 0.82).round(),
        y0: (h * 0.54).round(),
        y1: (h * 0.84).round(),
        threshFactor: factor,
      );

      final rawText = '${upper.text} ${lower.text}'.trim();
      final parsed = extractTwoCodes(rawText);
      final confs = [...upper.confs, ...lower.confs];
      final minConf = confs.isEmpty ? 0.0 : confs.reduce(math.min);
      final avgConf =
          confs.isEmpty ? 0.0 : confs.reduce((a, b) => a + b) / confs.length;
      final effectiveConf =
          parsed.error != null ? 0.0 : math.min(avgConf, minConf + 0.05);

      final res = CodeReadResult(
        bottleCode: parsed.bottleCode,
        labelCode: parsed.labelCode,
        confidence: effectiveConf,
        rawText: rawText,
        durationMs: sw.elapsedMilliseconds,
        engine: model.modelName,
        engineVersion: '2.0',
        error: parsed.error,
      );

      if (res.error == null) {
        sw.stop();
        return CodeReadResult(
          bottleCode: res.bottleCode,
          labelCode: res.labelCode,
          confidence: res.confidence,
          rawText: res.rawText,
          durationMs: sw.elapsedMilliseconds,
          engine: res.engine,
          engineVersion: res.engineVersion,
        );
      }
      bestResult ??= res;
    }

    sw.stop();
    return CodeReadResult(
      bottleCode: bestResult?.bottleCode,
      labelCode: bestResult?.labelCode,
      confidence: 0.0,
      rawText: bestResult?.rawText ?? '',
      durationMs: sw.elapsedMilliseconds,
      engine: model.modelName,
      engineVersion: '2.0',
      error: bestResult?.error ?? 'Could not read both codes.',
    );
  }

  ({String text, List<double> confs}) _readZone(
    MlpModel model,
    Float64List lum,
    int imgW,
    int imgH, {
    required int x0,
    required int x1,
    required int y0,
    required int y1,
    required double threshFactor,
  }) {
    final samples = <double>[];
    for (var y = y0; y < y1; y += 2) {
      for (var x = x0; x < x1; x += 2) {
        samples.add(lum[y * imgW + x]);
      }
    }
    if (samples.isEmpty) return (text: '', confs: []);
    samples.sort();
    final bgLum =
        samples[(samples.length * 0.80).floor().clamp(0, samples.length - 1)];
    final inkFloor =
        samples[(samples.length * 0.03).floor().clamp(0, samples.length - 1)];
    if (bgLum - inkFloor < 40.0) {
      return (text: '', confs: []);
    }
    final thresh = bgLum - (bgLum - inkFloor) * threshFactor;

    final zw = x1 - x0;
    final zh = y1 - y0;
    final visited = Uint8List(zw * zh);
    final rawComps =
        <({int x0, int y0, int x1, int y1, int area, double cy})>[];

    const dirs = [
      (-1, 0),
      (1, 0),
      (0, -1),
      (0, 1),
      (-1, -1),
      (1, -1),
      (-1, 1),
      (1, 1),
    ];

    final queue = Queue<int>();
    for (var ly = 0; ly < zh; ly++) {
      for (var lx = 0; lx < zw; lx++) {
        final lIdx = ly * zw + lx;
        if (visited[lIdx] != 0) continue;
        if (lum[(y0 + ly) * imgW + (x0 + lx)] >= thresh) continue;

        visited[lIdx] = 1;
        queue.add(lIdx);
        var minX = x0 + lx;
        var maxX = minX + 1;
        var minY = y0 + ly;
        var maxY = minY + 1;
        var area = 0;

        while (queue.isNotEmpty) {
          final cur = queue.removeFirst();
          final cy = cur ~/ zw;
          final cx = cur % zw;
          final gx = x0 + cx;
          final gy = y0 + cy;
          area++;
          if (gx < minX) minX = gx;
          if (gx + 1 > maxX) maxX = gx + 1;
          if (gy < minY) minY = gy;
          if (gy + 1 > maxY) maxY = gy + 1;

          for (final (dx, dy) in dirs) {
            final nx = cx + dx;
            final ny = cy + dy;
            if (nx < 0 || nx >= zw || ny < 0 || ny >= zh) continue;
            final nIdx = ny * zw + nx;
            if (visited[nIdx] != 0) continue;
            if (lum[(y0 + ny) * imgW + (x0 + nx)] < thresh) {
              visited[nIdx] = 1;
              queue.add(nIdx);
            }
          }
        }

        final cw = maxX - minX;
        final ch = maxY - minY;
        final isHyphenLike = cw >= 8 && cw <= 28 && ch >= 3 && ch <= 14;
        final isCharBandHeight = cw >= 6 && cw <= 140 && ch >= 18 && ch <= 78;
        if ((isCharBandHeight || isHyphenLike) && area >= 16) {
          rawComps.add((
            x0: minX,
            y0: minY,
            x1: maxX,
            y1: maxY,
            area: area,
            cy: (minY + maxY) / 2.0,
          ));
        }
      }
    }

    if (rawComps.isEmpty) return (text: '', confs: []);

    final cys = rawComps.map((c) => c.cy).toList()..sort();
    final medianCy = cys[cys.length ~/ 2];
    final lineRaw = rawComps
        .where((c) => (c.cy - medianCy).abs() <= 26.0)
        .toList()
      ..sort((a, b) => a.x0.compareTo(b.x0));

    // Split wide touching character blobs at vertical ink valleys
    final splitBoxes = <({int x0, int y0, int x1, int y1})>[];
    for (final comp in lineRaw) {
      final cw = comp.x1 - comp.x0;
      final ch = comp.y1 - comp.y0;
      if (ch >= 18 && cw > 48 && cw / ch > 0.92) {
        final pieces = _splitWideComponent(
          lum,
          imgW,
          (x0: comp.x0, y0: comp.y0, x1: comp.x1, y1: comp.y1),
          thresh,
        );
        if (pieces == null) {
          return (text: '', confs: []);
        }
        splitBoxes.addAll(pieces);
      } else {
        splitBoxes.add((x0: comp.x0, y0: comp.y0, x1: comp.x1, y1: comp.y1));
      }
    }

    final buf = StringBuffer();
    final confs = <double>[];
    for (final box in splitBoxes) {
      final vec = _normalizeGlyph(lum, imgW, box);
      final probs = model.predictProba(vec);
      var bestIdx = 0;
      for (var i = 1; i < probs.length; i++) {
        if (probs[i] > probs[bestIdx]) bestIdx = i;
      }
      final ch = model.classes[bestIdx];
      final conf = probs[bestIdx];
      if (conf < minCharConfidence) {
        buf.write('?');
      } else {
        buf.write(ch);
      }
      confs.add(conf);
    }

    final text = buf.toString();
    if (text.contains('?') || text.endsWith('-')) {
      return (text: '', confs: confs);
    }
    return (text: text, confs: confs);
  }

  /// Splits a merged multi-character component at the minimum vertical ink column.
  List<({int x0, int y0, int x1, int y1})>? _splitWideComponent(
    Float64List lum,
    int imgW,
    ({int x0, int y0, int x1, int y1}) box,
    double thresh, {
    int depth = 0,
  }) {
    final cw = box.x1 - box.x0;
    final ch = box.y1 - box.y0;
    if (cw <= 48 || cw / ch <= 0.92) return [box];
    if (depth >= 2) return null;

    final startX = box.x0 + (cw * 0.30).round();
    final endX = box.x0 + (cw * 0.70).round();
    var bestX = (startX + endX) ~/ 2;
    var minInk = 1 << 30;
    for (var x = startX; x <= endX; x++) {
      var colInk = 0;
      for (var y = box.y0; y < box.y1; y++) {
        if (lum[y * imgW + x] < thresh) colInk++;
      }
      if (colInk < minInk) {
        minInk = colInk;
        bestX = x;
      }
    }

    final left = _tighten(lum, imgW, box.x0, box.y0, bestX, box.y1, thresh);
    final right = _tighten(lum, imgW, bestX, box.y0, box.x1, box.y1, thresh);
    if (left == null || right == null) return null;

    final resLeft = _splitWideComponent(lum, imgW, left, thresh, depth: depth + 1);
    final resRight = _splitWideComponent(lum, imgW, right, thresh, depth: depth + 1);
    if (resLeft == null || resRight == null) return null;
    return [...resLeft, ...resRight];
  }

  ({int x0, int y0, int x1, int y1})? _tighten(
    Float64List lum,
    int imgW,
    int x0,
    int y0,
    int x1,
    int y1,
    double thresh,
  ) {
    var minX = x1;
    var maxX = x0;
    var minY = y1;
    var maxY = y0;
    for (var y = y0; y < y1; y++) {
      for (var x = x0; x < x1; x++) {
        if (lum[y * imgW + x] < thresh) {
          if (x < minX) minX = x;
          if (x + 1 > maxX) maxX = x + 1;
          if (y < minY) minY = y;
          if (y + 1 > maxY) maxY = y + 1;
        }
      }
    }
    if (minX >= maxX || minY >= maxY) return null;
    return (x0: minX, y0: minY, x1: maxX, y1: maxY);
  }

  List<double> _normalizeGlyph(
    Float64List lum,
    int imgW,
    ({int x0, int y0, int x1, int y1}) box,
  ) {
    final w = box.x1 - box.x0;
    final h = box.y1 - box.y0;
    double pMin = 255.0;
    double pMax = 0.0;
    for (var y = box.y0; y < box.y1; y++) {
      for (var x = box.x0; x < box.x1; x++) {
        final v = lum[y * imgW + x];
        if (v < pMin) pMin = v;
        if (v > pMax) pMax = v;
      }
    }
    final vec = List<double>.filled(_charW * _charH, 0.0);
    if (pMax - pMin < 15.0) return vec;

    final inv = Float64List(w * h);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        var val =
            ((pMax - lum[(box.y0 + y) * imgW + (box.x0 + x)]) / (pMax - pMin))
                .clamp(0.0, 1.0);
        if (val < 0.18) val = 0.0;
        inv[y * w + x] = val;
      }
    }

    final scale = math.min(
      (_charW - 2) / math.max(1, w),
      (_charH - 2) / math.max(1, h),
    );
    final nw = math.max(1, math.min(_charW, (w * scale).round()));
    final nh = math.max(1, math.min(_charH, (h * scale).round()));
    final ox = (_charW - nw) ~/ 2;
    final oy = (_charH - nh) ~/ 2;

    for (var dy = 0; dy < nh; dy++) {
      final sy = (dy + 0.5) * h / nh - 0.5;
      final y0 = sy.floor().clamp(0, h - 1);
      final y1 = (y0 + 1).clamp(0, h - 1);
      final fy = (sy - y0).clamp(0.0, 1.0);
      for (var dx = 0; dx < nw; dx++) {
        final sx = (dx + 0.5) * w / nw - 0.5;
        final x0 = sx.floor().clamp(0, w - 1);
        final x1 = (x0 + 1).clamp(0, w - 1);
        final fx = (sx - x0).clamp(0.0, 1.0);

        final v00 = inv[y0 * w + x0];
        final v10 = inv[y0 * w + x1];
        final v01 = inv[y1 * w + x0];
        final v11 = inv[y1 * w + x1];
        final val = (v00 * (1 - fx) * (1 - fy) +
                v10 * fx * (1 - fy) +
                v01 * (1 - fx) * fy +
                v11 * fx * fy)
            .clamp(0.0, 1.0);
        vec[(oy + dy) * _charW + (ox + dx)] = val;
      }
    }
    return vec;
  }
}
