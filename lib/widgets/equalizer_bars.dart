import 'dart:math';
import 'package:flutter/material.dart';
import '../core/app_theme.dart';

class EqualizerBars extends StatefulWidget {
  final bool isPlaying;
  final Color color;
  final double height;
  final int barCount;

  const EqualizerBars({
    super.key,
    required this.isPlaying,
    this.color = AppColors.accent,
    this.height = 18,
    this.barCount = 4,
  });

  @override
  State<EqualizerBars> createState() => _EqualizerBarsState();
}

class _EqualizerBarsState extends State<EqualizerBars> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 950),
    );
    if (widget.isPlaying) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant EqualizerBars oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPlaying && !_controller.isAnimating) {
      _controller.repeat();
    } else if (!widget.isPlaying && _controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final barWidth = widget.height >= 20 ? 3.4 : 2.8;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value * 2 * pi;
        return SizedBox(
          height: widget.height,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(widget.barCount, (i) {
              final wave = (sin(t + i * 1.35) + 1) / 2;
              final secondary = (cos(t * 2 + i * 0.9) + 1) / 2;
              final factor = widget.isPlaying
                  ? (0.22 + 0.52 * wave + 0.26 * secondary).clamp(0.2, 1.0)
                  : 0.24;
              return Container(
                width: barWidth,
                height: widget.height * factor,
                margin: const EdgeInsets.symmetric(horizontal: 1.3),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      widget.color,
                      widget.color.withValues(alpha: 0.72),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(barWidth),
                ),
              );
            }),
          ),
        );
      },
    );
  }
}
