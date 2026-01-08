import 'package:flutter/material.dart';
import '../theme/theme_provider.dart';

class DataGridColumn {
  final String? label;
  final Widget? labelWidget;
  final FlexColumnWidth width;
  final TextAlign align;
  final bool sortable;
  final Function(bool ascending)? onSort;

  const DataGridColumn({
    this.label,
    this.labelWidget,
    this.width = const FlexColumnWidth(1),
    this.align = TextAlign.left,
    this.sortable = false,
    this.onSort,
  }) : assert(label != null || labelWidget != null, 'Either label or labelWidget must be provided');
}

class DataGridRow {
  final List<Widget> cells;
  final VoidCallback? onTap;
  final bool selected;
  final Color? backgroundColor;

  const DataGridRow({
    required this.cells,
    this.onTap,
    this.selected = false,
    this.backgroundColor,
  });
}

class DataGrid extends StatelessWidget {
  final List<DataGridColumn> columns;
  final List<DataGridRow> rows;
  final bool isLoading;
  final Widget? emptyWidget;
  final int? sortColumnIndex;
  final bool sortAscending;

  const DataGrid({
    super.key,
    required this.columns,
    required this.rows,
    this.isLoading = false,
    this.emptyWidget,
    this.sortColumnIndex,
    this.sortAscending = true,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (rows.isEmpty) {
      return emptyWidget ??
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox, size: 48, color: AppColors.slate300),
                const SizedBox(height: 16),
                const Text(
                  'Kayıt bulunamadı',
                  style: TextStyle(color: AppColors.slate500),
                ),
              ],
            ),
          );
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppTheme.radius),
        border: Border.all(color: AppColors.slate200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: AppColors.slate50,
              border: Border(bottom: BorderSide(color: AppColors.slate200)),
              borderRadius: BorderRadius.vertical(top: Radius.circular(AppTheme.radius)),
            ),
            child: Row(
              children: columns.asMap().entries.map((entry) {
                final index = entry.key;
                final col = entry.value;
                return Expanded(
                  flex: col.width.value.toInt(),
                  child: InkWell(
                    onTap: col.sortable && col.onSort != null
                        ? () => col.onSort!(sortColumnIndex == index ? !sortAscending : true)
                        : null,
                    child: Row(
                      mainAxisAlignment:
                          col.align == TextAlign.center
                              ? MainAxisAlignment.center
                              : col.align == TextAlign.right
                              ? MainAxisAlignment.end
                              : MainAxisAlignment.start,
                      children: [
                        if (col.labelWidget != null)
                          col.labelWidget!
                        else
                          Text(
                            col.label!.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: AppColors.slate500,
                            ),
                          ),
                        if (col.sortable) ...[
                          const SizedBox(width: 4),
                          Icon(
                            sortColumnIndex == index
                                ? (sortAscending ? Icons.arrow_upward : Icons.arrow_downward)
                                : Icons.unfold_more, // Default sort icon
                            size: 14,
                            color: sortColumnIndex == index ? AppColors.slate700 : AppColors.slate400,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Scrollable Rows
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                children: rows.map((row) {
                  return InkWell(
                    onTap: row.onTap,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      decoration: BoxDecoration(
                        color: row.selected ? AppColors.slate100 : (row.backgroundColor ?? Colors.white),
                        border: const Border(bottom: BorderSide(color: AppColors.slate100)),
                      ),
                      child: Row(
                        children: row.cells.asMap().entries.map((entry) {
                          final index = entry.key;
                          final widget = entry.value;
                          final col = columns[index];
                          return Expanded(
                            flex: col.width.value.toInt(),
                            child: Align(
                              alignment: col.align == TextAlign.center
                                  ? Alignment.center
                                  : col.align == TextAlign.right
                                  ? Alignment.centerRight
                                  : Alignment.centerLeft,
                              child: widget,
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
