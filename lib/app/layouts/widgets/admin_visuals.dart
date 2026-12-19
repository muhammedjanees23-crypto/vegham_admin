import 'package:flutter/material.dart';

class AdminVisuals {
  AdminVisuals._();

  static const sidebarDark = Color(0xFF043D2B);
  static const lime = Color(0xFFA8F132);
  static const page = Color(0xFFF5F8F7);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFE2E7E5);
  static const ink = Color(0xFF111827);
  static const muted = Color(0xFF58645F);
  static const green = Color(0xFF087B30);
  static const paleGreen = Color(0xFFE4F8E8);
}

/// Vector geometry drawn with Flutter Canvas. No images or dependencies.
class BottomWaves extends CustomPainter {
  const BottomWaves({required this.sidebar});
  final bool sidebar;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final path = Path()
      ..moveTo(0, h * .81)
      ..cubicTo(w * .24, h * .40, w * .43, h * .94, w * .62, h * .49)
      ..cubicTo(w * .76, h * .11, w * .91, h * .16, w, h * .02)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      path,
      Paint()..color = sidebar ? AdminVisuals.lime : const Color(0xFFE4F6DD),
    );
    final lower = Path()
      ..moveTo(0, h * .97)
      ..cubicTo(w * .18, h * .80, w * .42, h * 1.05, w * .65, h * .77)
      ..cubicTo(w * .77, h * .67, w * .92, h * .68, w, h * .53)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(
      lower,
      Paint()..color = sidebar
          ? const Color(0xFF64BB26)
          : const Color(0xFFCDEFD9),
    );
  }

  @override
  bool shouldRepaint(covariant BottomWaves oldDelegate) =>
      oldDelegate.sidebar != sidebar;
}
