// lib/widgets/airplane_marker.dart
// Custom SVG-based airplane icon used on the map marker.
// Drawn entirely in Flutter — no external asset file needed.

import 'package:flutter/material.dart';

class AirplaneMarker extends StatelessWidget {
  final double size;
  final Color color;

  const AirplaneMarker({
    super.key,
    this.size = 4008,
    this.color = const Color(0xFF424242),
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size * 1.8,
      height: size * 1.8,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.85),
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.25),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Center(
        child: CustomPaint(
          size: Size(size, size),
          painter: _AirplanePainter(color: color),
        ),
      ),
    );
  }
}

class _AirplanePainter extends CustomPainter {
  final Color color;
  _AirplanePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final w = size.width;
    final h = size.height;

    // ── Fuselage ──────────────────────────────────────────────────────────
    final fuselage = Path()
      ..moveTo(w * 0.50, h * 0.05)   // nose
      ..lineTo(w * 0.56, h * 0.55)
      ..lineTo(w * 0.50, h * 0.60)
      ..lineTo(w * 0.44, h * 0.55)
      ..close();
    canvas.drawPath(fuselage, paint);

    // ── Main wings ────────────────────────────────────────────────────────
    final leftWing = Path()
      ..moveTo(w * 0.50, h * 0.35)
      ..lineTo(w * 0.02, h * 0.62)
      ..lineTo(w * 0.10, h * 0.65)
      ..lineTo(w * 0.50, h * 0.48)
      ..close();
    canvas.drawPath(leftWing, paint);

    final rightWing = Path()
      ..moveTo(w * 0.50, h * 0.35)
      ..lineTo(w * 0.98, h * 0.62)
      ..lineTo(w * 0.90, h * 0.65)
      ..lineTo(w * 0.50, h * 0.48)
      ..close();
    canvas.drawPath(rightWing, paint);

    // ── Tail fins ─────────────────────────────────────────────────────────
    final leftTail = Path()
      ..moveTo(w * 0.50, h * 0.55)
      ..lineTo(w * 0.22, h * 0.82)
      ..lineTo(w * 0.30, h * 0.84)
      ..lineTo(w * 0.50, h * 0.68)
      ..close();
    canvas.drawPath(leftTail, paint);

    final rightTail = Path()
      ..moveTo(w * 0.50, h * 0.55)
      ..lineTo(w * 0.78, h * 0.82)
      ..lineTo(w * 0.70, h * 0.84)
      ..lineTo(w * 0.50, h * 0.68)
      ..close();
    canvas.drawPath(rightTail, paint);

    // ── Vertical stabiliser ───────────────────────────────────────────────
    final vStab = Path()
      ..moveTo(w * 0.48, h * 0.55)
      ..lineTo(w * 0.47, h * 0.90)
      ..lineTo(w * 0.53, h * 0.90)
      ..lineTo(w * 0.52, h * 0.55)
      ..close();
    canvas.drawPath(vStab, paint);
  }

  @override
  bool shouldRepaint(_AirplanePainter old) => old.color != color;
}

/// Small airplane icon for the active-aircraft table row.
class AirplaneRowIcon extends StatelessWidget {
  const AirplaneRowIcon({super.key});

  @override
  Widget build(BuildContext context) {
    return const Icon(
      Icons.airplanemode_active,
      size: 16,
      color: Color(0xFF1A73E8),
    );
  }
}
