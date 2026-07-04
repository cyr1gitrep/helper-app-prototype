import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final double blur;
  final double opacity;
  final Color color;
  final BorderRadius borderRadius;
  final Border? border;
  final List<BoxShadow>? shadow;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;

  const GlassCard({
    super.key,
    required this.child,
    this.blur = 0.0,
    this.opacity = 1.0,
    this.color = Colors.white,
    this.borderRadius = const BorderRadius.all(Radius.circular(24)),
    this.border,
    this.shadow,
    this.padding,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    // Determine card style based on background color passed
    final isDark = color == AppColors.textPrimary || color == Colors.black;
    final isPrimary = color == AppColors.primary;

    Color bg;
    Border? cardBorder;

    if (isDark) {
      bg = AppColors.textPrimary;
      cardBorder = null;
    } else if (isPrimary) {
      bg = AppColors.primary;
      cardBorder = null;
    } else {
      bg = AppColors.surface; // Solid white
      cardBorder = border ?? Border.all(
        color: AppColors.border, // E5E5EA
        width: 1.0,
      );
    }

    return Container(
      width: width,
      height: height,
      padding: padding,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: borderRadius,
        border: cardBorder,
        boxShadow: shadow ?? [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}
