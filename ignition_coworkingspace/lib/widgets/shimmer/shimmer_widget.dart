import 'package:flutter/material.dart';
import 'package:ignition_coworkingspace/core/constant/app_color.dart';

/// Shared sweep so every bone in a group moves together.
class Shimmer extends StatefulWidget {
  const Shimmer({
    super.key,
    required this.child,
    this.baseColor = AppColors.line,
    this.highlightColor = const Color(0xFFFBF8F3),
  });

  final Widget child;
  final Color baseColor;
  final Color highlightColor;

  static ShimmerData of(BuildContext context) {
    final data = context.dependOnInheritedWidgetOfExactType<_ShimmerScope>();
    assert(data != null, 'ShimmerBone must be placed inside a Shimmer');
    return data!.data;
  }

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class ShimmerData {
  const ShimmerData({
    required this.progress,
    required this.baseColor,
    required this.highlightColor,
  });

  final double progress;
  final Color baseColor;
  final Color highlightColor;
}

class _ShimmerScope extends InheritedWidget {
  const _ShimmerScope({required this.data, required super.child});

  final ShimmerData data;

  @override
  bool updateShouldNotify(_ShimmerScope oldWidget) => data != oldWidget.data;
}

class _ShimmerState extends State<Shimmer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      return _ShimmerScope(
        data: ShimmerData(
          progress: 0,
          baseColor: widget.baseColor,
          highlightColor: widget.baseColor,
        ),
        child: widget.child,
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return _ShimmerScope(
          data: ShimmerData(
            progress: _controller.value,
            baseColor: widget.baseColor,
            highlightColor: widget.highlightColor,
          ),
          child: child!,
        );
      },
      child: widget.child,
    );
  }
}

/// Placeholder bar painted with the parent [Shimmer] sweep.
class ShimmerBone extends StatelessWidget {
  const ShimmerBone({
    super.key,
    required this.height,
    this.width,
    this.radius = 6,
  });

  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final data = Shimmer.of(context);
    final center = -1.6 + 3.2 * data.progress;

    return Container(
      width: width ?? double.infinity,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment(center - 1, 0),
          end: Alignment(center + 1, 0),
          colors: [
            data.baseColor,
            data.baseColor,
            data.highlightColor,
            data.baseColor,
            data.baseColor,
          ],
          stops: const [0.0, 0.35, 0.5, 0.65, 1.0],
        ),
      ),
    );
  }
}
