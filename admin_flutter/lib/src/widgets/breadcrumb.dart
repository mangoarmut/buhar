import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/theme_provider.dart';

/// Breadcrumb navigation component
/// Usage: Breadcrumb(items: ['Home', 'Dashboard', 'Analytics'])
class Breadcrumb extends StatelessWidget {
  final List<String> items;
  final Function(int)? onTap;

  const Breadcrumb({
    super.key,
    required this.items,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textColor = isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final activeColor = isDark ? AppColors.darkText : AppColors.lightText;

    return Row(
      children: [
        for (int i = 0; i < items.length; i++) ...[
          if (i > 0) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Icon(
                LucideIcons.chevronRight,
                size: 14,
                color: textColor.withOpacity(0.4),
              ),
            ),
          ],
          GestureDetector(
            onTap: onTap != null && i < items.length - 1 ? () => onTap!(i) : null,
            child: MouseRegion(
              cursor: i < items.length - 1 ? SystemMouseCursors.click : SystemMouseCursors.basic,
              child: Text(
                items[i],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: i == items.length - 1 ? FontWeight.w600 : FontWeight.w400,
                  color: i == items.length - 1 ? activeColor : textColor,
                  letterSpacing: -0.2,
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
