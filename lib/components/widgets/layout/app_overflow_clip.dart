import 'package:flutter/widgets.dart';

enum AppClipSide { top, left, right, bottom }

class AppOverflowClip extends StatelessWidget {
  const AppOverflowClip({
    super.key,
    required this.sides,
    required this.overflow,
    required this.child,
  });

  final List<AppClipSide> sides;
  final double overflow;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRect(clipper: _OverflowClipper(sides: sides, overflow: overflow), child: child);
  }
}

class _OverflowClipper extends CustomClipper<Rect> {
  const _OverflowClipper({required this.sides, required this.overflow});

  final List<AppClipSide> sides;
  final double overflow;

  @override
  Rect getClip(Size size) {
    double extent(AppClipSide side) => sides.contains(side) ? overflow : 0;

    return Rect.fromLTRB(
      -extent(AppClipSide.left),
      -extent(AppClipSide.top),
      size.width + extent(AppClipSide.right),
      size.height + extent(AppClipSide.bottom),
    );
  }

  @override
  bool shouldReclip(_OverflowClipper oldClipper) => oldClipper.overflow != overflow || !_isSameSides(oldClipper.sides);

  bool _isSameSides(List<AppClipSide> other) => other.length == sides.length && other.every(sides.contains);
}
