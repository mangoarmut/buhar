import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/theme_provider.dart';

class GlobalSearchBar extends StatelessWidget {
  const GlobalSearchBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 320,
      height: 36,
      decoration: BoxDecoration(
        color: AppColors.slate100,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.transparent),
      ),
      child: Row(
        children: [
          const SizedBox(width: 10),
          const Icon(LucideIcons.search, size: 16, color: AppColors.slate400),
          const SizedBox(width: 8),
          const Text(
            'Hızlı arama...',
            style: TextStyle(
              color: AppColors.slate400,
              fontSize: 13,
            ),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            margin: const EdgeInsets.only(right: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: AppColors.slate200),
            ),
            child: const Text(
              'Ctrl K',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: AppColors.slate400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
