import 'package:flutter/material.dart';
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
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor, // Seamless header
        border: Border(bottom: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: [
          // Left: Breadcrumbs
          Breadcrumbs(
            selectedIndex: selectedIndex,
            onItemSelected: onItemSelected,
          ),

          const Spacer(),

          // Center/Right: Search
          const GlobalSearchBar(),

          const SizedBox(width: 24),

          // Right: Actions (passed from AdminLayout)
          if (actions != null) ...actions!,
        ],
      ),
    );
  }
}
