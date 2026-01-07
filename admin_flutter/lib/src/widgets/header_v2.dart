import 'package:flutter/material.dart';
import 'dart:ui';
import '../theme/theme_provider.dart';
import 'breadcrumbs.dart';
import 'global_search_bar.dart';

class HeaderV2 extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;
  final List<Widget>? actions;

  const HeaderV2({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
    this.actions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    
    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
        child: Container(
          height: 64,
          padding: const EdgeInsets.symmetric(horizontal: 24),
          decoration: BoxDecoration(
            color: (isDark ? Colors.grey[900] : Colors.white)?.withOpacity(0.85),
            border: Border(
              bottom: BorderSide(color: theme.dividerColor.withOpacity(0.3), width: 0.5),
            ),
          ),
          child: Row(
            children: [
              // Left: Breadcrumbs
              Breadcrumbs(
                selectedIndex: selectedIndex,
                onItemSelected: onItemSelected,
              ),

              const Spacer(),

              // Center/Right: Search with max width constraint
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: const GlobalSearchBar(),
              ),

              const SizedBox(width: 24),

              // Right: Actions (passed from AdminLayout)
              if (actions != null) ...actions!,
            ],
          ),
        ),
      ),
    );
  }
}

