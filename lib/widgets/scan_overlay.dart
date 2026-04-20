import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Overlay animé de scan positionné sur la caméra.
class ScanOverlay extends StatefulWidget {
  final bool isScanning;
  const ScanOverlay({super.key, required this.isScanning});

  @override
  State<ScanOverlay> createState() => _ScanOverlayState();
}

class _ScanOverlayState extends State<ScanOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scanLine;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    _scanLine = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Dark overlay with transparent center
        CustomPaint(
          painter: _OverlayPainter(),
          child: const SizedBox.expand(),
        ),
        // Corner brackets + scan line
        Center(
          child: SizedBox(
            width: 280,
            height: 280,
            child: Stack(
              children: [
                // Corner brackets
                ..._buildCorners(),
                // Animated scan line
                if (widget.isScanning)
                  AnimatedBuilder(
                    animation: _scanLine,
                    builder: (context, _) {
                      return Positioned(
                        top: 20 + (_scanLine.value * 240),
                        left: 10,
                        right: 10,
                        child: Container(
                          height: 2,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                Colors.transparent,
                                AppTheme.primary.withOpacity(0.8),
                                AppTheme.primary,
                                AppTheme.primary.withOpacity(0.8),
                                Colors.transparent,
                              ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: AppTheme.primary.withOpacity(0.5),
                                blurRadius: 6,
                                spreadRadius: 2,
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
        ),
        // Label
        Positioned(
          bottom: 120,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                widget.isScanning ? '🔍 Analyse en cours...' : '📷 Pointe vers tes aliments',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  List<Widget> _buildCorners() {
    const size = 30.0;
    const thickness = 3.0;
    const color = AppTheme.primary;

    Widget corner(bool top, bool left) {
      return Positioned(
        top: top ? 0 : null,
        bottom: top ? null : 0,
        left: left ? 0 : null,
        right: left ? null : 0,
        child: SizedBox(
          width: size,
          height: size,
          child: CustomPaint(
            painter: _CornerPainter(
              top: top,
              left: left,
              color: color,
              thickness: thickness,
            ),
          ),
        ),
      );
    }

    return [
      corner(true, true),
      corner(true, false),
      corner(false, true),
      corner(false, false),
    ];
  }
}

class _OverlayPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.black.withOpacity(0.55);
    const holeSize = 280.0;
    final holeRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2),
      width: holeSize,
      height: holeSize,
    );
    final path = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height))
      ..addRRect(RRect.fromRectAndRadius(holeRect, const Radius.circular(16)))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}

class _CornerPainter extends CustomPainter {
  final bool top;
  final bool left;
  final Color color;
  final double thickness;

  const _CornerPainter({
    required this.top,
    required this.left,
    required this.color,
    required this.thickness,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = thickness
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    final x1 = left ? 0.0 : size.width;
    final x2 = left ? size.width : 0.0;
    final y1 = top ? 0.0 : size.height;
    final y2 = top ? size.height : 0.0;

    final path = Path()
      ..moveTo(x2, y1)
      ..lineTo(x1, y1)
      ..lineTo(x1, y2);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_) => false;
}
