import 'package:flutter/material.dart';

class FadeSlideAnimation extends StatelessWidget {
  final Widget child;
  final int index;
  final bool isVertical;

  const FadeSlideAnimation({
    Key? key,
    required this.child,
    required this.index,
    this.isVertical = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder(
      duration: Duration(milliseconds: 600 + (index * 100)),
      curve: Curves.easeOut,
      tween: Tween<double>(begin: 0.0, end: 1.0),
      builder: (context, double value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: isVertical
                ? Offset(0.0, 30 * (1 - value))
                : Offset(30 * (1 - value), 0.0),
            child: child,
          ),
        );
      },
      child: child,
    );
  }
} 