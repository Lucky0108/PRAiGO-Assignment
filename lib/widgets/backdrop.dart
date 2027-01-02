import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'look.dart';

/// The dark background with faint map contours that sits behind every screen.
class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: night,
    child: Stack(
      fit: StackFit.expand,
      children: [
        const RepaintBoundary(child: CustomPaint(painter: _Contours())),
        child,
      ],
    ),
  );
}

class _Contours extends CustomPainter {
  const _Contours();

  @override
  void paint(Canvas canvas, Size size) {
    final pen = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..color = line.withValues(alpha: 0.38);
    // Rings around a hill off the top right corner, bent by two slow waves.
    final centre = Offset(size.width * 1.05, size.height * 0.12);
    final reach = size.height + size.width;
    for (var radius = 40.0; radius < reach; radius += 44) {
      final ring = Path();
      for (var step = 0; step <= 120; step++) {
        final angle = step / 120 * 2 * pi;
        final bend =
            1 + 0.16 * sin(angle * 3 + radius / 190) + 0.07 * sin(angle * 5);
        final point = centre + Offset.fromDirection(angle, radius * bend);
        step == 0
            ? ring.moveTo(point.dx, point.dy)
            : ring.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(ring, pen);
    }
  }

  @override
  bool shouldRepaint(_Contours oldDelegate) => false;
}
