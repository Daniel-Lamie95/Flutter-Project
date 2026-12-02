import 'package:flutter/material.dart';
import '../../../core/theme/app_theme.dart';

class InternMapLogo extends StatelessWidget {
  final bool isDark;
  final double size;

  const InternMapLogo({
    super.key,
    this.isDark = false,
    this.size = 72,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Image.asset(
          'Skills/logo.png',
          width: size,
          height: size,
          fit: BoxFit.contain,
        ),
        const SizedBox(height: 12),
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: size * 0.42,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
            children: [
              TextSpan(
                text: 'Launch',
                style: TextStyle(
                  color: isDark ? AppColors.white : AppColors.textDark,
                ),
              ),
              const TextSpan(
                text: 'Path',
                style: TextStyle(color: AppColors.primaryLight),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
