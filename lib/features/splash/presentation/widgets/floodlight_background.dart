import 'package:flutter/material.dart';

import '../../../../design_system/design_system.dart';

/// Vector stadium floodlight: mint glow, light beam, bulb grid, faint pitch lines.
/// Mirrors horizontally in RTL.
class FloodlightBackground extends StatelessWidget {
  const FloodlightBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return RepaintBoundary(
      child: CustomPaint(painter: _FloodlightPainter(isRtl: isRtl)),
    );
  }
}

class _FloodlightPainter extends CustomPainter {
  const _FloodlightPainter({required this.isRtl});
  final bool isRtl;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    canvas.drawRect(Offset.zero & size, Paint()..color = AppColors.obsidian);

    if (isRtl) {
      canvas.translate(w, 0);
      canvas.scale(-1, 1);
    }

    // Soft glow around the light panel
    final glowC = Offset(w * 0.9, h * 0.38);
    canvas.drawCircle(
      glowC,
      w * 1.05,
      Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.electricMint.withAlpha(95),
            AppColors.electricMint.withAlpha(34),
            Colors.transparent,
          ],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: glowC, radius: w * 1.05)),
    );

    // Light beam falling toward bottom-left
    final beam = Path()
      ..moveTo(w * 0.80, h * 0.37)
      ..lineTo(w * 0.98, h * 0.37)
      ..lineTo(w * 0.98, h * 0.80)
      ..lineTo(-w * 0.10, h * 0.62)
      ..close();
    canvas.drawPath(
      beam,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [
            AppColors.electricMint.withAlpha(60),
            Colors.transparent,
          ],
        ).createShader(Rect.fromLTWH(0, h * 0.35, w, h * 0.45)),
    );

    // Bulb grid
    final bulb = Paint()..color = Colors.white.withAlpha(235);
    final halo = Paint()..color = AppColors.electricMint.withAlpha(55);
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 5; c++) {
        final o = Offset(
          w * (0.80 + c * 0.034) + r * w * 0.006,
          h * (0.340 + r * 0.017) - c * h * 0.0025,
        );
        canvas.drawCircle(o, 5, halo);
        canvas.drawCircle(o, 2.2, bulb);
      }
    }

    // Faint pitch markings
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = AppColors.electricMint.withAlpha(26);
    canvas.drawCircle(Offset(w * 0.78, h * 0.64), w * 0.13, line);
    canvas.drawRect(Rect.fromLTRB(w * 0.88, h * 0.60, w * 1.1, h * 0.69), line);
    canvas.drawRect(Rect.fromLTRB(w * 0.72, h * 0.52, w * 1.1, h * 0.78), line);
  }

  @override
  bool shouldRepaint(covariant _FloodlightPainter old) => old.isRtl != isRtl;
}
