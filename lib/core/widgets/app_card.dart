import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

class AppCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final double? width;
  final EdgeInsetsGeometry padding;

  const AppCard({
    super.key,
    required this.child,
    this.onTap,
    this.width,
    this.padding = const EdgeInsets.all(16),
  });

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    final card = AnimatedContainer(
      duration: const Duration(milliseconds: 120),
      width: widget.width,
      padding: widget.padding,
      decoration: BoxDecoration(
        color: _isPressed ? AppColors.lavenderBg : AppColors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: _isPressed ? AppColors.primary : AppColors.border,
          width: _isPressed ? 1.5 : 1.0,
        ),
      ),
      child: widget.child,
    );

    if (widget.onTap == null) return card;
    return GestureDetector(
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _isPressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        child: card,
      ),
    );
  }
}
