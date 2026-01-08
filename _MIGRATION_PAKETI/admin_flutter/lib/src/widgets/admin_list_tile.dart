import 'package:flutter/material.dart';
import '../theme/theme_provider.dart';

class AdminListTile extends StatelessWidget {
  final Widget? leading;
  final Widget title;
  final Widget? subtitle;
  final Widget? trailing;
  final List<Widget>? actions;
  final VoidCallback? onTap;
  final bool? isSelected;
  final ValueChanged<bool?>? onSelect;
  final Widget? statusBadge;
  final Color? accentColor;

  const AdminListTile({
    super.key,
    this.leading,
    required this.title,
    this.subtitle,
    this.trailing,
    this.actions,
    this.onTap,
    this.isSelected,
    this.onSelect,
    this.statusBadge,
    this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white, // Pure white instead of theme.cardColor (purple)
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected == true 
              ? theme.primaryColor 
              : (accentColor ?? theme.dividerColor),
          width: isSelected == true ? 2 : 0.5, // Thin border
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center, // Center vertically
              children: [
                // 1. Checkbox (Optional)
                if (onSelect != null) ...[
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: isSelected ?? false,
                      onChanged: onSelect,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                      activeColor: theme.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                ],

                // 2. Leading (Image/Icon)
                if (leading != null) ...[
                  leading!,
                  const SizedBox(width: 16),
                ],

                // 3. Main Content (Title + Subtitle)
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      DefaultTextStyle(
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ) ?? const TextStyle(fontWeight: FontWeight.bold),
                        child: title,
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        DefaultTextStyle(
                          style: theme.textTheme.bodySmall ?? const TextStyle(color: Colors.grey),
                          child: subtitle!,
                        ),
                      ],
                    ],
                  ),
                ),

                // 4. Status Badge (Mobile/Desktop friendly position)
                if (statusBadge != null) ...[
                  const SizedBox(width: 12),
                  statusBadge!,
                ],

                // 5. Trailing info (Price, etc.)
                if (trailing != null) ...[
                  const SizedBox(width: 16),
                  trailing!,
                ],

                // 6. Actions (Edit/Delete buttons)
                if (actions != null && actions!.isNotEmpty) ...[
                   const SizedBox(width: 16),
                   ...actions!,
                ]
              ],
            ),
          ),
        ),
      ),
    );
  }
}
