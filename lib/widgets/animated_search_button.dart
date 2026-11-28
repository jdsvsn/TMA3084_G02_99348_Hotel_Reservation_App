import 'package:flutter/material.dart';

import '../theme.dart';

/// Search button that shrinks slightly and loses its glow while pressed.
class AnimatedSearchButton extends StatefulWidget {
  final VoidCallback onPressed;
  final String label;

  const AnimatedSearchButton({
    super.key,
    required this.onPressed,
    this.label = 'Search Rooms',
  });

  @override
  State<AnimatedSearchButton> createState() => _AnimatedSearchButtonState();
}

class _AnimatedSearchButtonState extends State<AnimatedSearchButton> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        key: const Key('searchButtonScale'),
        scale: _pressed ? 0.94 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: AnimatedContainer(
          key: const Key('searchButtonGlow'),
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: AppColors.coral.withValues(
                  alpha: _pressed ? 0.15 : 0.45,
                ),
                blurRadius: _pressed ? 4 : 16,
                offset: Offset(0, _pressed ? 2 : 6),
              ),
            ],
          ),
          child: FilledButton.icon(
            key: const Key('searchButton'),
            onPressed: widget.onPressed,
            icon: const Icon(Icons.search),
            label: Text(widget.label),
          ),
        ),
      ),
    );
  }
}
