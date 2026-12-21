
import 'dart:math';
import 'package:flutter/material.dart';

class WaveProgress extends StatefulWidget {
  final double size;
  final double progress;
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
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addObserver(this);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _resumeAnimation();
    } else {
      _controller.stop(canceled: false);
    }
  }

  void _resumeAnimation() {
    if (_controller.value >= 1.0) {
      _controller.value = 0.0;
    }

    _controller.forward().then((_) {
      if (mounted &&
          WidgetsBinding.instance.lifecycleState ==
              AppLifecycleState.resumed) {
        _controller.repeat();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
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
            RepaintBoundary(
              child: CustomPaint(
                painter: _WavePainter(
                  animation: _controller,
                  progress: widget.progress,
                  color: widget.fillColor,
                ),
              ),
            ),

            if (widget.borderColor != Colors.transparent)
              RepaintBoundary(
                child: CustomPaint(
                  painter: _BorderPainter(
                    color: widget.borderColor,
                    width: widget.borderWidth,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _WavePainter extends CustomPainter {
  final Animation<double> animation;
  final double progress;
  final Color color;

  late final Paint _paint = Paint()..color = color;

  _WavePainter({
    required this.animation,
    required this.progress,
    required this.color,
  }) : super(repaint: animation);

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0) return;

    final double p = progress.clamp(0.0, 100.0) / 100.0;
    final double waterLevel = size.height * (1.0 - p);
    final double phase = animation.value * 2 * pi;

    final path = Path()
      ..moveTo(0, waterLevel);

    for (double x = 0; x <= size.width; x += 2) {
      final double y = waterLevel +
          sin((x / size.width * 4 * pi) + phase) * 8;

      path.lineTo(x, y);
    }

    path
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, _paint);
  }

  @override
  bool shouldRepaint(covariant _WavePainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.animation != animation;
  }
}

class _BorderPainter extends CustomPainter {
  final Color color;
  final double width;

  late final Paint _paint = Paint()
    ..color = color
    ..style = PaintingStyle.stroke
    ..strokeWidth = width;

  _BorderPainter({
    required this.color,
    required this.width,
  });

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(
      size.center(Offset.zero),
      size.width / 2,
      _paint,
    );
  }

  @override
  bool shouldRepaint(covariant _BorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.width != width;
  }
}
