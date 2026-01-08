import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:buhar_server_client/buhar_server_client.dart';
import '../theme/theme_provider.dart';

class OrderTableView extends StatelessWidget {
  final List<ShopOrder> orders;
  final Set<int> selectedIds;
  final Function(int) onToggleSelection;
  final Function() onSelectAll;
  final Function(ShopOrder) onSelectOrder;
  final Function(ShopOrder) onPrint; // Add print callback

  const OrderTableView({
    super.key,
    required this.orders,
    required this.selectedIds,
    required this.onToggleSelection,
    required this.onSelectAll,
    required this.onSelectOrder,
    required this.onPrint,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Desktop View
        if (constraints.maxWidth > 768) {
          return _DesktopOrderTable(
            orders: orders,
            selectedIds: selectedIds,
            onToggleSelection: onToggleSelection,
            onSelectAll: onSelectAll,
            onSelectOrder: onSelectOrder,
            onPrint: onPrint,
          );
        }
        
        // Mobile View
        return _MobileOrderList(
          orders: orders,
          onSelectOrder: onSelectOrder,
          onPrint: onPrint,
        );
      },
    );
  }
}

// ==========================================
// DESKTOP TABLE VIEW
// ==========================================
class _DesktopOrderTable extends StatelessWidget {
  final List<ShopOrder> orders;
  final Set<int> selectedIds;
  final Function(int) onToggleSelection;
  final Function() onSelectAll;
  final Function(ShopOrder) onSelectOrder;
  final Function(ShopOrder) onPrint;

  const _DesktopOrderTable({
    required this.orders,
    required this.selectedIds,
    required this.onToggleSelection,
    required this.onSelectAll,
    required this.onSelectOrder,
    required this.onPrint,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allSelected = orders.isNotEmpty && selectedIds.length == orders.length;

    return Column(
      children: [
        // Header Row
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: theme.cardColor,
            border: Border(bottom: BorderSide(color: theme.dividerColor)),
          ),
          child: Row(
            children: [
              // Checkbox Column
              SizedBox(
                width: 40,
                child: Checkbox(
                  value: allSelected,
                  onChanged: (val) => onSelectAll(),
                  activeColor: theme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ),
              Expanded(flex: 2, child: _HeaderCell('SİPARİŞ NO', icon: LucideIcons.hash)),
              Expanded(flex: 3, child: _HeaderCell('MÜŞTERİ', icon: LucideIcons.user)),
              Expanded(flex: 2, child: _HeaderCell('TARİH', icon: LucideIcons.calendar)),
              Expanded(flex: 2, child: _HeaderCell('TUTAR', icon: LucideIcons.dollarSign)),
              Expanded(flex: 2, child: _HeaderCell('DURUM', icon: LucideIcons.activity)),
              const SizedBox(width: 48), // Action
            ],
          ),
        ),
        
        // Data Rows
        Expanded(
          child: ListView.builder(
            itemCount: orders.length,
            itemBuilder: (context, index) {
              final order = orders[index];
              return _OrderTableRow(
                order: order,
                isSelected: order.id != null && selectedIds.contains(order.id!),
                onToggle: () { if (order.id != null) onToggleSelection(order.id!); },
                onSelect: () => onSelectOrder(order),
                onPrint: () => onPrint(order),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _OrderTableRow extends StatelessWidget {
  final ShopOrder order;
  final bool isSelected;
  final VoidCallback onToggle;
  final VoidCallback onSelect;
  final VoidCallback onPrint;

  const _OrderTableRow({
    required this.order,
    required this.isSelected,
    required this.onToggle,
    required this.onSelect,
    required this.onPrint,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onSelect,
      hoverColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? theme.primaryColor.withOpacity(0.05) : theme.cardColor,
          border: Border(bottom: BorderSide(color: theme.dividerColor)),
        ),
        child: Row(
          children: [
             SizedBox(
                width: 40,
                child: Checkbox(
                  value: isSelected,
                  onChanged: (_) => onToggle(),
                  activeColor: theme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ),
            // Order No
            Expanded(
              flex: 2, 
              child: Text('#${order.orderNumber}', style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold))
            ),
            
            // Customer
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(order.customerName, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                  if (order.customerPhone.isNotEmpty)
                    Text(order.customerPhone, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            
            // Date
            Expanded(
              flex: 2,
              child: Text(_formatDate(order.createdAt), style: theme.textTheme.bodySmall),
            ),
            
            // Total
            Expanded(
              flex: 2, 
              child: Text(
                _formatCurrency(order.total), 
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              )
            ),
            
            // Status
            Expanded(flex: 2, child: _OrderStatusBadge(status: order.status)),
            
            // Actions
            SizedBox(
              width: 48,
              child: IconButton(
                icon: const Icon(LucideIcons.printer, size: 16),
                onPressed: onPrint,
                tooltip: 'Yazdır',
                color: theme.iconTheme.color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// MOBILE LIST VIEW
// ==========================================
class _MobileOrderList extends StatelessWidget {
  final List<ShopOrder> orders;
  final Function(ShopOrder) onSelectOrder;
  final Function(ShopOrder) onPrint;

  const _MobileOrderList({
    required this.orders,
    required this.onSelectOrder,
    required this.onPrint,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: orders.length,
      itemBuilder: (context, index) {
        return _OrderCard(
          order: orders[index],
          onTap: () => onSelectOrder(orders[index]),
          onPrint: () => onPrint(orders[index]),
        );
      },
    );
  }
}

class _OrderCard extends StatelessWidget {
  final ShopOrder order;
  final VoidCallback onTap;
  final VoidCallback onPrint;

  const _OrderCard({required this.order, required this.onTap, required this.onPrint});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('#${order.orderNumber}', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                    Text(_formatDate(order.createdAt), style: theme.textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Container(
                      width: 40, height: 40,
                      decoration: BoxDecoration(
                        color: theme.primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(LucideIcons.user, color: theme.primaryColor, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(order.customerName, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
                          Text(order.customerPhone, style: theme.textTheme.bodySmall),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Tutar', style: theme.textTheme.labelSmall),
                        Text(
                          _formatCurrency(order.total), 
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ],
                    ),
                    _OrderStatusBadge(status: order.status),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==========================================
// SHARED COMPONENTS
// ==========================================
class _HeaderCell extends StatelessWidget {
  final String title;
  final IconData icon;
  
  const _HeaderCell(this.title, {required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Theme.of(context).hintColor),
        const SizedBox(width: 8),
        Text(title, style: Theme.of(context).textTheme.labelSmall?.copyWith(letterSpacing: 0.5)),
      ],
    );
  }
}

class _OrderStatusBadge extends StatelessWidget {
  final OrderStatus status;

  const _OrderStatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;

    switch (status) {
      case OrderStatus.pending: color = Colors.amber; label = 'Beklemede'; break;
      case OrderStatus.confirmed: color = Colors.blue; label = 'Onaylandı'; break;
      case OrderStatus.processing: color = Colors.orange; label = 'Hazırlanıyor'; break;
      case OrderStatus.shipped: color = Colors.indigo; label = 'Kargoda'; break;
      case OrderStatus.delivered: color = Colors.teal; label = 'Teslim Edildi'; break;
      case OrderStatus.completed: color = Colors.green; label = 'Tamamlandı'; break;
      case OrderStatus.cancelled: color = Colors.red; label = 'İptal'; break;
      default: color = Colors.grey; label = status.name;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Text(
        label,
        style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold),
      ),
    );
  }
}

// Helpers
String _formatCurrency(double value) {
  return '₺${value.toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
}

String _formatDate(DateTime? date) {
  if (date == null) return '-';
  return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year}';
}
