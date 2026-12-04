import 'package:flutter/material.dart';
import 'package:vine_butler/components/page_transition.dart';

class FadeNavigation extends StatefulWidget {
  const FadeNavigation({
    super.key,
    required this.currentIndex,
    required this.children,
    this.instantIndexes = const {},
  });

  final int currentIndex;
  final List<Widget> children;
  final Set<int> instantIndexes;

  @override
  State<FadeNavigation> createState() => _FadeNavigationState();
}

class _FadeNavigationState extends State<FadeNavigation> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: AppPageTransition.fadeDuration,
    value: 1,
  );
  late final Animation<double> _fadeIn = _controller.drive(CurveTween(curve: Curves.easeOut));
  late final Animation<double> _fadeOut = ReverseAnimation(_fadeIn);

  int? _previousIndex;

  @override
  void initState() {
    super.initState();
    _controller.addStatusListener(_onStatusChanged);
  }

  @override
  void didUpdateWidget(FadeNavigation oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.currentIndex == widget.currentIndex) { return; }

    if (widget.instantIndexes.contains(oldWidget.currentIndex) || widget.instantIndexes.contains(widget.currentIndex)) {
      _previousIndex = null;
      _controller.value = 1;
      return;
    }

    _previousIndex = oldWidget.currentIndex;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onStatusChanged(AnimationStatus status) {
    if (status != AnimationStatus.completed) { return; }
    if (_previousIndex == null) { return; }

    setState(() => _previousIndex = null);
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        for (var index = 0; index < widget.children.length; index++) _branch(index),
      ],
    );
  }

  Widget _branch(int index) {
    final isCurrent = index == widget.currentIndex;
    final isPrevious = index == _previousIndex;

    return Offstage(
      offstage: !isCurrent && !isPrevious,
      child: TickerMode(
        enabled: isCurrent,
        child: FadeTransition(
          opacity: isCurrent ? _fadeIn : (isPrevious ? _fadeOut : kAlwaysCompleteAnimation),
          child: widget.children[index],
        ),
      ),
    );
  }
}
