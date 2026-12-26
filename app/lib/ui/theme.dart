import 'package:flutter/material.dart';

import '../domain/models.dart';

class JalTheme {
  static const Color bg = Color(0xFFFCFBF6);
  static const Color paper = Color(0xFFFFFEF9);
  static const Color heroBg = Color(0xFFFCF7EC);
  static const Color ink = Color(0xFF0C3936);
  static const Color text = Color(0xFF162F2D);
  static const Color muted = Color(0xFF5D716C);
  static const Color teal = Color(0xFF00675A);
  static const Color primary = Color(0xFF005B50);
  static const Color primaryHover = Color(0xFF08473F);
  static const Color line = Color(0xFFDCE2DA);
  static const Color legendBg = Color(0xFFF2F4ED);
  static const Color rowHover = Color(0xFFF2F7EE);
  static const Color avatarBg = Color(0xFFF9DFAD);
  static const Color avatarFg = Color(0xFF633812);

  static const Color danger = Color(0xFF943C16);
  static const Color dangerBg = Color(0xFFFCE9DB);
  static const Color warn = Color(0xFF915611);
  static const Color warnBg = Color(0xFFFFF0CE);
  static const Color ok = Color(0xFF006653);
  static const Color okBg = Color(0xFFDCF2EA);

  // Kept for semantic compatibility
  static const Color surface = bg;
  static const Color card = paper;

  static TextStyle serif(
    double size, {
    FontWeight weight = FontWeight.w500,
    Color color = ink,
  }) =>
      TextStyle(
        fontFamily: 'Georgia',
        fontFamilyFallback: const ['Noto Sans Devanagari'],
        fontSize: size,
        fontWeight: weight,
        color: color,
        letterSpacing: -0.04 * size,
        height: 1.12,
      );

  static ThemeData get light => ThemeData(
        useMaterial3: true,
        fontFamilyFallback: const ['Noto Sans Devanagari'],
        colorScheme: ColorScheme.fromSeed(
          seedColor: primary,
          primary: primary,
          surface: bg,
        ),
        scaffoldBackgroundColor: bg,
        appBarTheme: const AppBarTheme(
          backgroundColor: paper,
          foregroundColor: ink,
          elevation: 0,
          scrolledUnderElevation: 1,
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: paper,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: line),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(0, 46),
            padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: ink,
            backgroundColor: const Color(0xAAFFFEF9),
            side: const BorderSide(color: Color(0xFF809D91)),
            minimumSize: const Size(0, 46),
            padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 13),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      );
}

({String label, Color fg, Color bg}) sampleStateBadge(
  SampleState state, {
  bool hindi = false,
}) {
  return switch (state) {
    SampleState.pending => (
        label: hindi ? 'लंबित' : 'Pending',
        fg: const Color(0xFF495651),
        bg: const Color(0xFFECEEEA),
      ),
    SampleState.retakeNeeded => (
        label: hindi ? 'दोबारा लें' : 'Retake needed',
        fg: JalTheme.warn,
        bg: JalTheme.warnBg,
      ),
    SampleState.unreadable => (
        label: hindi ? 'अपठनीय' : 'Unreadable',
        fg: JalTheme.warn,
        bg: JalTheme.warnBg,
      ),
    SampleState.collected => (
        label: hindi ? 'संग्रहीत' : 'Collected',
        fg: JalTheme.ok,
        bg: JalTheme.okBg,
      ),
    SampleState.conflict => (
        label: hindi ? 'टकराव' : 'Conflict',
        fg: JalTheme.danger,
        bg: JalTheme.dangerBg,
      ),
    SampleState.handoverMatched => (
        label: hindi ? 'मिलान सफल' : 'Pair matched',
        fg: const Color(0xFF285F47),
        bg: const Color(0xFFE7F3E8),
      ),
    SampleState.referred => (
        label: hindi ? 'लैब को भेजा' : 'Referred',
        fg: JalTheme.warn,
        bg: JalTheme.warnBg,
      ),
    SampleState.resolved => (
        label: hindi ? 'निर्णित' : 'Resolved',
        fg: const Color(0xFF495651),
        bg: const Color(0xFFECEEEA),
      ),
  };
}

({String label, Color fg, Color bg}) batchStateBadge(
  BatchState state, {
  bool hindi = false,
}) {
  return switch (state) {
    BatchState.collecting => (
        label: hindi ? 'संग्रह' : 'Collecting',
        fg: JalTheme.ok,
        bg: JalTheme.okBg,
      ),
    BatchState.ready => (
        label: hindi ? 'भेजने योग्य' : 'Ready to send',
        fg: const Color(0xFF285F47),
        bg: const Color(0xFFE7F3E8),
      ),
    BatchState.locked => (
        label: hindi ? 'समीक्षा में' : 'In review',
        fg: const Color(0xFF275E88),
        bg: const Color(0xFFE3EDF9),
      ),
    BatchState.needsAttention => (
        label: hindi ? 'जाँच आवश्यक' : 'Needs attention',
        fg: JalTheme.danger,
        bg: JalTheme.dangerBg,
      ),
  };
}

/// Pill badge with leading 7px dot matching `.badge` in `style.css`.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.label,
    required this.fg,
    required this.bg,
  });

  final String label;
  final Color fg;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: fg, shape: BoxShape.circle),
          ),
          const SizedBox(width: 7),
          Text(
            label,
            style: TextStyle(
              color: fg,
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

/// Miniature landscape stamp matching `vignette(k)` in `public/ui.js`.
class VillageVignette extends StatelessWidget {
  const VillageVignette({super.key, required this.seed, this.width = 68});

  final int seed;
  final double width;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(7),
      child: CustomPaint(
        size: Size(width, width * 62 / 84),
        painter: _VignettePainter(seed),
      ),
    );
  }
}

class _VignettePainter extends CustomPainter {
  _VignettePainter(this.seed);
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    const palettes = [
      (Color(0xFFF7D693), Color(0xFFBD642E), Color(0xFF1A6456)),
      (Color(0xFFBCE3DD), Color(0xFF227E77), Color(0xFF133F42)),
      (Color(0xFFFFD5B1), Color(0xFFC96739), Color(0xFF765233)),
      (Color(0xFFD7E4B7), Color(0xFF60907D), Color(0xFF114F4C)),
    ];
    final p = palettes[seed % 4];
    final w = size.width;
    final h = size.height;

    canvas.drawRect(Offset.zero & size, Paint()..color = p.$1);
    canvas.drawCircle(
      Offset(w * 0.71, h * 0.27),
      w * 0.12,
      Paint()..color = const Color(0xFFFFFCDD),
    );
    final hill = Path()
      ..moveTo(0, h * 0.55)
      ..lineTo(w * 0.20, h * 0.34)
      ..lineTo(w * 0.46, h * 0.58)
      ..lineTo(w * 0.71, h * 0.39)
      ..lineTo(w, h * 0.58)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(hill, Paint()..color = p.$2.withValues(alpha: 0.55));

    final fg = Path()
      ..moveTo(0, h * 0.66)
      ..quadraticBezierTo(w * 0.35, h * 0.52, w, h * 0.60)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(fg, Paint()..color = p.$3);

    // Village house or school roof
    final houseRect = Rect.fromLTWH(w * 0.24, h * 0.45, w * 0.38, h * 0.21);
    canvas.drawRect(houseRect, Paint()..color = const Color(0xFFFFF4CC));
    final roof = Path()
      ..moveTo(w * 0.18, h * 0.47)
      ..lineTo(w * 0.43, h * 0.31)
      ..lineTo(w * 0.68, h * 0.47)
      ..close();
    canvas.drawPath(roof, Paint()..color = const Color(0xFFB14A21));
  }

  @override
  bool shouldRepaint(covariant _VignettePainter old) => old.seed != seed;
}
