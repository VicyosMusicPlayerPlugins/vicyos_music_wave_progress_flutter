import 'dart:math';
import 'package:flutter/material.dart';

class WaveProgress extends StatefulWidget {
  final double size;
  final double progress; // 0 → 100
  final Color fillColor;
  final Color borderColor;
  final double borderWidth;

  const WaveProgress({
    super.key,
    required this.size,
    required this.progress,
    required this.fillColor,
    this.borderColor = Colors.transparent,
    this.borderWidth = 4,
  });

  @override
  State<WaveProgress> createState() => _WaveProgressState();
}

class _WaveProgressState extends State<WaveProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: widget.size,
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            // 🌊 Waves
            AnimatedBuilder(
              animation: _controller,
              builder: (_, __) {
                return CustomPaint(
                  painter: _WavePainter(
                    animationValue: _controller.value,
                    progress: widget.progress,
                    color: widget.fillColor,
                  ),
                );
              },
            ),

            // 🔵 Border (drawn separately to avoid clipping issues)
            if (widget.borderColor != Colors.transparent)
              CustomPaint(
                painter: _BorderPainter(
                  color: widget.borderColor,
                  width: widget.borderWidth,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final double animationValue;
  final double progress;
  final Color color;

  _WavePainter({
    required this.animationValue,
    required this.progress,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final double p = (progress.clamp(0, 100)) / 100;
    final double waterLevel = size.height * (1 - p);

    final path = Path();

    path.moveTo(0, waterLevel);

    for (double x = 0; x <= size.width; x++) {
      final y = waterLevel +
          sin(
            (x / size.width * 2 * pi * 2) +
                (animationValue * 2 * pi),
          ) *
              8;

      path.lineTo(x, y);
    }

    path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      path,
      Paint()..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) => true;
}

class _BorderPainter extends CustomPainter {
  final Color color;
  final double width;

  _BorderPainter({
    required this.color,
    required this.width,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = width;

    canvas.drawCircle(
      size.center(Offset.zero),
      size.width / 2,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _BorderPainter oldDelegate) => false;
}
