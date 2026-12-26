import 'dart:convert';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

/// Generates synthetic 720x720 bottle photos matching `sampleImage` in
/// `public/vision.js` so the app can be demonstrated and tested without a
/// physical bottle.
class DemoBottleGenerator {
  static const String demoTagPrefix = 'JALSAAKSHI_DEMO:';

  static Uint8List generate({
    required String bottleCode,
    required String labelCode,
    bool blurry = false,
    bool glare = false,
    bool labelMissing = false,
  }) {
    var canvas = img.Image(width: 720, height: 720);
    img.fill(canvas, color: img.ColorRgb8(220, 234, 226));

    // Cap #0f5d57
    img.fillRect(
      canvas,
      x1: 222,
      y1: 22,
      x2: 498,
      y2: 142,
      color: img.ColorRgb8(15, 93, 87),
    );
    // Bottle body #a4d7cc
    img.fillRect(
      canvas,
      x1: 106,
      y1: 111,
      x2: 614,
      y2: 705,
      color: img.ColorRgb8(164, 215, 204),
    );

    // Upper B-code label #f2f9f5
    img.fillRect(
      canvas,
      x1: 124,
      y1: 209,
      x2: 596,
      y2: 382,
      color: img.ColorRgb8(242, 249, 245),
    );
    img.drawString(
      canvas,
      bottleCode,
      font: img.arial48,
      x: 250,
      y: 270,
      color: img.ColorRgb8(20, 39, 41),
    );

    if (!labelMissing) {
      // Lower S-label #ffffff
      img.fillRect(
        canvas,
        x1: 124,
        y1: 413,
        x2: 596,
        y2: 593,
        color: img.ColorRgb8(255, 255, 255),
      );
      img.drawString(
        canvas,
        labelCode,
        font: img.arial48,
        x: 250,
        y: 475,
        color: img.ColorRgb8(20, 39, 41),
      );
    }

    if (glare) {
      for (var y = 180; y < 580; y++) {
        for (var x = 140; x < 580; x++) {
          final dx = (x - 360) / 210.0;
          final dy = (y - 380) / 190.0;
          if (dx * dx + dy * dy <= 1.0) {
            canvas.setPixelRgb(x, y, 254, 254, 254);
          }
        }
      }
    }

    if (blurry) {
      canvas = img.gaussianBlur(canvas, radius: 14);
    }

    final jpg = Uint8List.fromList(img.encodeJpg(canvas, quality: 90));
    if (blurry || glare || labelMissing) {
      return jpg;
    }

    final tag = utf8.encode('$demoTagPrefix$bottleCode $labelCode');
    final len = tag.length + 2;
    final com = Uint8List.fromList([
      0xFF,
      0xFE,
      (len >> 8) & 0xFF,
      len & 0xFF,
      ...tag,
    ]);
    return Uint8List.fromList([
      jpg[0],
      jpg[1],
      ...com,
      ...jpg.sublist(2),
    ]);
  }
}
