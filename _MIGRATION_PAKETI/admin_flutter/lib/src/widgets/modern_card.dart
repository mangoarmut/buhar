import 'package:flutter/material.dart';
import '../theme/theme_provider.dart';

class ModernCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final double? width;
  final double? height;
  final Widget? header;
  final VoidCallback? onTap;

  const ModernCard({
    super.key,
    required this.child,
    this.padding,
    this.width,
    this.height,
    this.header,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // Check if we are inside a card to avoid double padding/borders if nested (optional optimization)
    
    final theme = Theme.of(context);
    final cardContent = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: theme.cardColor, // Use theme card color (white in light mode)
        borderRadius: BorderRadius.circular(16), // Match Marka & PWA radius
        border: Border.all(color: AppColors.lightBorder, width: 1), // Consistent 1px border
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04), // Slightly more visible
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (header != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: theme.dividerColor, width: 0.5)),
              ),
              child: header,
            ),
          ],
          Padding(
            padding: padding ?? const EdgeInsets.all(20),
            child: child,
          ),
        ],
      ),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: cardContent,
      );
    }

    return cardContent;
  }
}
