import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/theme_provider.dart';
import 'modern_card.dart';

class StatCardV2 extends StatelessWidget {
  final String title;
  final String value;
  final String? trend; // e.g. "+15%" or "-2.3%"
  final bool isTrendUp;
  final IconData icon;
  final Color? iconColor;

  const StatCardV2({
    super.key,
    required this.title,
    required this.value,
    this.trend,
    this.isTrendUp = true,
    required this.icon,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return ModernCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: AppColors.slate500,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    value,
                    style: const TextStyle(
                      color: AppColors.slate900,
                      fontSize: 28, // Bigger
                      fontWeight: FontWeight.bold,
                      letterSpacing: -1.0,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: (iconColor ?? AppColors.slate500).withValues(alpha: 0.1), // V2 Opacity
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, size: 24, color: iconColor ?? AppColors.slate500),
              ),
            ],
          ),
          if (trend != null) ...[
            const SizedBox(height: 16),
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: isTrendUp ? AppColors.emerald.withValues(alpha: 0.1) : AppColors.rose.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isTrendUp ? LucideIcons.trendingUp : LucideIcons.trendingDown,
                        size: 14,
                        color: isTrendUp ? AppColors.emerald : AppColors.rose,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        trend!,
                        style: TextStyle(
                          color: isTrendUp ? AppColors.emerald : AppColors.rose,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                const Text(
                  'geçen aydan beri',
                  style: TextStyle(color: AppColors.slate400, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
