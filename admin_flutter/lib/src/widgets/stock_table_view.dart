import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:buhar_server_client/buhar_server_client.dart'; // Serverpod
import '../models/product_extensions.dart'; // Extensions
import '../theme/theme_provider.dart';

class StockTableView extends StatelessWidget {
  final List<Product> products;
  final Map<String, String> categoryMap;
  final Function(Product) onEdit;
  final Function(Product, int) onUpdateStock;
  final Function(ProductVariant, int) onUpdateVariantStock;

  const StockTableView({
    super.key,
    required this.products,
    required this.categoryMap,
    required this.onEdit,
    required this.onUpdateStock,
    required this.onUpdateVariantStock,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Desktop View (Table)
        if (constraints.maxWidth > 768) {
          return _DesktopStockTable(
            products: products, 
            categoryMap: categoryMap, 
            onEdit: onEdit, 
            onUpdateStock: onUpdateStock, 
            onUpdateVariantStock: onUpdateVariantStock
          );
        }
        
        // Mobile View (Widget/Cards)
        return _MobileStockList(
          products: products, 
          categoryMap: categoryMap, 
          onEdit: onEdit, 
          onUpdateStock: onUpdateStock
        );
      },
    );
  }
}

// ==========================================
// DESKTOP TABLE VIEW
// ==========================================
class _DesktopStockTable extends StatelessWidget {
  final List<Product> products;
  final Map<String, String> categoryMap;
  final Function(Product) onEdit;
  final Function(Product, int) onUpdateStock;
  final Function(ProductVariant, int) onUpdateVariantStock;

  const _DesktopStockTable({
    required this.products,
    required this.categoryMap,
    required this.onEdit,
    required this.onUpdateStock,
    required this.onUpdateVariantStock,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Header Row
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
          ),
          child: Row(
            children: [
              Expanded(flex: 3, child: _HeaderCell('ÜRÜN', icon: LucideIcons.box)),
              Expanded(flex: 2, child: _HeaderCell('KATEGORİ', icon: LucideIcons.folder)),
              Expanded(flex: 2, child: _HeaderCell('STOK', icon: LucideIcons.barChart)),
              Expanded(flex: 2, child: _HeaderCell('FİYAT', icon: LucideIcons.dollarSign)),
              Expanded(flex: 1, child: _HeaderCell('DURUM', icon: LucideIcons.activity)),
              const SizedBox(width: 48),
            ],
          ),
        ),
        
        // Data Rows
        Expanded(
          child: ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              return StockTableRow(
                product: products[index],
                categoryName: categoryMap[products[index].categoryId?.toString()] ?? '-',
                onEdit: () => onEdit(products[index]),
                onUpdateStock: (qty) => onUpdateStock(products[index], qty),
                onUpdateVariantStock: (variant, qty) => onUpdateVariantStock(variant, qty),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ==========================================
// MOBILE LIST VIEW (WIDGETS)
// ==========================================
class _MobileStockList extends StatelessWidget {
  final List<Product> products;
  final Map<String, String> categoryMap;
  final Function(Product) onEdit;
  final Function(Product, int) onUpdateStock;

  const _MobileStockList({
    required this.products,
    required this.categoryMap,
    required this.onEdit,
    required this.onUpdateStock,
  });

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: products.length,
      itemBuilder: (context, index) {
        return _StockProductCard(
          product: products[index],
          categoryName: categoryMap[products[index].categoryId?.toString()] ?? '-',
          onEdit: () => onEdit(products[index]),
        );
      },
    );
  }
}

class _StockProductCard extends StatelessWidget {
  final Product product;
  final String categoryName;
  final VoidCallback onEdit;

  const _StockProductCard({
    required this.product, 
    required this.categoryName,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String? imageUrl = product.imageUrl;
    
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
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: imageUrl != null && imageUrl.isNotEmpty
                      ? Image.network(imageUrl, width: 48, height: 48, fit: BoxFit.cover, errorBuilder: (c,o,s) => Icon(LucideIcons.image, size: 24))
                      : Container(width: 48, height: 48, color: theme.colorScheme.surfaceContainerHighest, child: Icon(LucideIcons.image, size: 24, color: theme.iconTheme.color)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.name, style: theme.textTheme.titleMedium, maxLines: 1, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 2),
                      Text(product.sku ?? '-', style: theme.textTheme.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(LucideIcons.edit3, size: 18),
                  onPressed: onEdit,
                  color: theme.primaryColor,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _MobileStatItem('Fiyat', '${product.price.toStringAsFixed(2)} ₺'),
                _MobileStatItem('Stok', '${product.stockQuantity}', isStock: true),
                _StatusChip(isActive: product.isActive, isSmall: true),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileStatItem extends StatelessWidget {
  final String label;
  final String value;
  final bool isStock;

  const _MobileStatItem(this.label, this.value, {this.isStock = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall),
        Text(
          value, 
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.w600,
            color: isStock ? (int.tryParse(value) == 0 ? Colors.red : Colors.green) : null
          )
        ),
      ],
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

class StockTableRow extends StatefulWidget {
  final Product product;
  final String categoryName;
  final VoidCallback onEdit;
  final Function(int) onUpdateStock;
  final Function(ProductVariant, int) onUpdateVariantStock;

  const StockTableRow({
    super.key,
    required this.product,
    required this.categoryName,
    required this.onEdit,
    required this.onUpdateStock,
    required this.onUpdateVariantStock,
  });

  @override
  State<StockTableRow> createState() => _StockTableRowState();
}

class _StockTableRowState extends State<StockTableRow> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final hasVariants = p.variants != null && p.variants!.isNotEmpty;
    final theme = Theme.of(context);
    final String? imageUrl = p.imageUrl;
    
    return Column(
      children: [
        // Main Row
        InkWell(
          onTap: hasVariants ? () => setState(() => _isExpanded = !_isExpanded) : null,
          hoverColor: theme.colorScheme.surfaceContainerHighest.withOpacity(0.3),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: theme.cardColor,
              border: Border(bottom: BorderSide(color: theme.dividerColor)),
            ),
            child: Row(
              children: [
                // Product Info
                Expanded(
                  flex: 3,
                  child: Row(
                    children: [
                      if (hasVariants)
                         Icon(_isExpanded ? LucideIcons.chevronDown : LucideIcons.chevronRight, size: 16, color: theme.iconTheme.color),
                      if (!hasVariants) const SizedBox(width: 16),
                      const SizedBox(width: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: imageUrl != null && imageUrl.isNotEmpty
                            ? Image.network(imageUrl, width: 40, height: 40, fit: BoxFit.cover, errorBuilder: (c,o,s) => Icon(LucideIcons.image, size: 20))
                            : Container(width: 40, height: 40, color: theme.colorScheme.surfaceContainerHighest, child: Icon(LucideIcons.image, size: 20, color: theme.iconTheme.color)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text(p.sku ?? '-', style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Category
                Expanded(flex: 2, child: Text(widget.categoryName, style: theme.textTheme.bodyMedium)),
                
                // Stock
                Expanded(
                  flex: 2,
                  child: hasVariants 
                      ? Text('${p.variants!.length} Varyant', style: theme.textTheme.bodyMedium?.copyWith(color: theme.primaryColor))
                      : _StockIndicator(quantity: p.stockQuantity, threshold: p.lowStockThreshold),
                ),
                
                // Price
                Expanded(flex: 2, child: Text('${p.price.toStringAsFixed(2)} ₺', style: theme.textTheme.bodyMedium?.copyWith(fontFamily: 'Monospace', fontWeight: FontWeight.w500))),
                
                // Status
                Expanded(flex: 1, child: _StatusChip(isActive: p.isActive)),
                
                // Actions
                SizedBox(
                  width: 48,
                  child: IconButton(
                    icon: const Icon(LucideIcons.edit3, size: 16),
                    onPressed: widget.onEdit,
                    color: theme.iconTheme.color,
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Variants Expansion
        if (_isExpanded && hasVariants)
          Container(
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.1),
            child: Column(
              children: p.variants!.map((v) => _VariantRow(
                variant: v, 
                onUpdate: (qty) => widget.onUpdateVariantStock(v, qty)
              )).toList(),
            ),
          ),
      ],
    );
  }
}

class _VariantRow extends StatelessWidget {
  final ProductVariant variant;
  final Function(int) onUpdate;

  const _VariantRow({required this.variant, required this.onUpdate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: theme.dividerColor.withValues(alpha: 0.5))),
      ),
      child: Row(
        children: [
          const SizedBox(width: 80), // Indent
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Icon(LucideIcons.cornerDownRight, size: 14, color: theme.hintColor),
                const SizedBox(width: 8),
                Text(variant.name, style: theme.textTheme.bodyMedium),
                const SizedBox(width: 8),
                Text(variant.sku ?? '-', style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const Expanded(flex: 2, child: SizedBox()), // Skip Category
          Expanded(
            flex: 2,
            child: _StockIndicator(quantity: variant.stockQuantity, threshold: 10, isSmall: true),
          ),
          Expanded(
            flex: 2,
            child: variant.price != null 
                ? Text('${variant.price!.toStringAsFixed(2)} ₺', style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor))
                : const SizedBox(),
          ),
          Expanded(flex: 1, child: _StatusChip(isActive: variant.isActive, isSmall: true)),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _StockIndicator extends StatelessWidget {
  final int quantity;
  final int threshold;
  final bool isSmall;

  const _StockIndicator({required this.quantity, required this.threshold, this.isSmall = false});

  @override
  Widget build(BuildContext context) {
    // Simplified logic for theme consistency
    Color color = quantity == 0 ? Colors.red : (quantity <= threshold ? Colors.orange : Colors.green);
    double percent = (quantity / 50).clamp(0.0, 1.0); 
    
    return Row(
      children: [
        SizedBox(
          width: 30, 
          child: Text('$quantity', style: TextStyle(
            fontWeight: FontWeight.bold, 
            fontSize: isSmall ? 12 : 13,
            color: color
          ))
        ),
        Expanded(
          child: Container(
            height: 4,
            margin: const EdgeInsets.only(right: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: percent,
                backgroundColor: color.withValues(alpha: 0.1),
                valueColor: AlwaysStoppedAnimation<Color>(color),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final bool isActive;
  final bool isSmall;

  const _StatusChip({required this.isActive, this.isSmall = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isActive ? Colors.green.withValues(alpha: 0.1) : Colors.red.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: isActive ? Colors.green.withValues(alpha: 0.2) : Colors.red.withValues(alpha: 0.2)),
      ),
      child: Text(
        isActive ? 'Aktif' : 'Pasif',
        style: TextStyle(
          color: isActive ? Colors.green.shade700 : Colors.red.shade700,
          fontSize: isSmall ? 10 : 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
