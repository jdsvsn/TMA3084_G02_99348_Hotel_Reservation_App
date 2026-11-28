import 'package:flutter/material.dart';

/// Fades and slides [child] in, starting a little later for each [index]
/// so a list appears one item after another.
class StaggeredEntry extends StatelessWidget {
  final Animation<double> parent;
  final int index;
  final int count;
  final Widget child;

  const StaggeredEntry({
    super.key,
    required this.parent,
    required this.index,
    required this.count,
    required this.child,
  });

  /// The slice of [parent] that belongs to item [index] of [count].
  static Interval intervalFor(int index, int count) {
    if (count <= 1) return const Interval(0, 1, curve: Curves.easeOutCubic);
    const itemShare = 0.5;
    final start = (1 - itemShare) * index / (count - 1);
    return Interval(start, start + itemShare, curve: Curves.easeOutCubic);
  }

  @override
  Widget build(BuildContext context) {
    final animation = CurvedAnimation(
      parent: parent,
      curve: intervalFor(index, count),
    );
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(animation),
        child: child,
      ),
    );
  }
}
