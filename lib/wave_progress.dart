import 'dart:math';
import 'package:flutter/material.dart';

class WaveProgress extends StatefulWidget {
  final double size;
  final Color borderColor;
  final Color fillColor;
  final double progress;

  const WaveProgress({
    Key? key,
    required this.size,
    required this.borderColor,
    required this.fillColor,
    required this.progress,
  }) : super(key: key);

  @override
  State<WaveProgress> createState() => _WaveProgressState();
}

class _WaveProgressState extends State<WaveProgress>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller;

  @override
  void initState() {
    super.initState();
    controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    )..repeat();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: Align(
        alignment: Alignment.center,
        child: ClipOval(
          child: AnimatedBuilder(
            animation: controller,
            builder: (context, child) {
              return CustomPaint(
                size: Size(widget.size, widget.size),
                painter: WaveProgressPainter(
                  animation: controller,
                  borderColor: widget.borderColor,
                  fillColor: widget.fillColor,
                  progress: widget.progress,
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class WaveProgressPainter extends CustomPainter {
  final Animation<double> animation;
  final Color borderColor;
  final Color fillColor;
  final double progress;

  WaveProgressPainter({
    required this.animation,
    required this.borderColor,
    required this.fillColor,
    required this.progress,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    final double p = progress.clamp(0, 100) / 100;
    final double baseHeight = (1 - p) * size.height;

    // Small wave
    _drawWave(
      canvas,
      size,
      baseHeight,
      4.2,
      4.0,
      fillColor.withOpacity(0.5),
      pi,
    );

    // Big wave
    _drawWave(
      canvas,
      size,
      baseHeight,
      2.2,
      10.0,
      fillColor,
      0,
    );

    // Border (perfect circle)
    if (borderColor != Colors.transparent) {
      final paint = Paint()
        ..color = borderColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = size.width * 0.04;

      canvas.drawCircle(
        Offset(size.width / 2, size.height / 2),
        size.width / 2,
        paint,
      );
    }
  }

  void _drawWave(
      Canvas canvas,
      Size size,
      double baseHeight,
      double frequency,
      double amplitude,
      Color color,
      double phaseShift,
      ) {
    final paint = Paint()..color = color;
    final path = Path()..moveTo(0, baseHeight);

    for (double x = 0; x <= size.width; x++) {
      final y = baseHeight +
          sin(
            (x / size.width * 2 * pi * frequency) +
                (animation.value * 2 * pi) +
                phaseShift,
          ) *
              amplitude;

      path.lineTo(x, y);
    }

    path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
