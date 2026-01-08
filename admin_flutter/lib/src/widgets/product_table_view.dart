import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:buhar_server_client/buhar_server_client.dart'; // Serverpod Product
import '../theme/theme_provider.dart';

class ProductTableView extends StatelessWidget {
  final List<Product> products;
  final Map<String, String> categoryMap; // Legacy Map (String ID -> Name)
  final Set<int> selectedIds; // Updated to int
  final Function(int) onToggleSelection; // Updated to int
  final Function() onSelectAll;
  final Function(Product) onSelectProduct;

  const ProductTableView({
    super.key,
    required this.products,
    required this.categoryMap,
    required this.selectedIds,
    required this.onToggleSelection,
    required this.onSelectAll,
    required this.onSelectProduct,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth > 768) {
          return _DesktopProductTable(
            products: products,
            categoryMap: categoryMap,
            selectedIds: selectedIds,
            onToggleSelection: onToggleSelection,
            onSelectAll: onSelectAll,
            onSelectProduct: onSelectProduct,
          );
        }
        return _MobileProductList(
          products: products,
          categoryMap: categoryMap,
          onSelectProduct: onSelectProduct,
        );
      },
    );
  }
}

// ==========================================
// DESKTOP TABLE
// ==========================================
class _DesktopProductTable extends StatelessWidget {
  final List<Product> products;
  final Map<String, String> categoryMap;
  final Set<int> selectedIds;
  final Function(int) onToggleSelection;
  final Function() onSelectAll;
  final Function(Product) onSelectProduct;

  const _DesktopProductTable({
    required this.products,
    required this.categoryMap,
    required this.selectedIds,
    required this.onToggleSelection,
    required this.onSelectAll,
    required this.onSelectProduct,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final allSelected = products.isNotEmpty && selectedIds.length == products.length;

    return Column(
      children: [
        // Header
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: theme.cardColor,
            border: Border(bottom: BorderSide(color: theme.dividerColor)),
          ),
          child: Row(
            children: [
              SizedBox(
                width: 40,
                child: Checkbox(
                  value: allSelected,
                  onChanged: (val) => onSelectAll(),
                  activeColor: theme.primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ),
              Expanded(flex: 3, child: _HeaderCell('ÜRÜN', icon: LucideIcons.package)),
              Expanded(flex: 2, child: _HeaderCell('KATEGORİ', icon: LucideIcons.folder)),
              Expanded(flex: 2, child: _HeaderCell('FİYAT', icon: LucideIcons.dollarSign)),
              Expanded(flex: 2, child: _HeaderCell('STOK', icon: LucideIcons.boxSelect)),
              Expanded(flex: 1, child: _HeaderCell('DURUM', icon: LucideIcons.activity)),
              const SizedBox(width: 48), // Action
            ],
          ),
        ),
        
        // List
        Expanded(
          child: ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              // categoryId is int? in Serverpod, map is String. No match usually.
              // We'll try toString() but IDs likely differ.
              final catName = categoryMap[product.categoryId?.toString()] ?? '-';
              
              return _ProductTableRow(
                product: product,
                categoryName: catName,
                isSelected: selectedIds.contains(product.id),
                onToggle: () => onToggleSelection(product.id!),
                onSelect: () => onSelectProduct(product),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ProductTableRow extends StatelessWidget {
  final Product product;
  final String categoryName;
  final bool isSelected;
  final VoidCallback onToggle;
  final VoidCallback onSelect;

  const _ProductTableRow({
    required this.product,
    required this.categoryName,
    required this.isSelected,
    required this.onToggle,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    // Image Logic
    final String? imageUrl = (product.galleryUrls != null && product.galleryUrls!.isNotEmpty)
        ? product.galleryUrls!.first
        : product.imageUrl;
    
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
            // Product Info (Image + Name + SKU)
            Expanded(
              flex: 3,
              child: Row(
                children: [
                  Container(
                    width: 40, height: 40,
                    decoration: BoxDecoration(
                      color: theme.scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: theme.dividerColor),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: imageUrl != null && imageUrl.isNotEmpty
                       ? Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (c,o,s) => Icon(LucideIcons.image, size: 20, color: theme.hintColor))
                       : Icon(LucideIcons.image, size: 20, color: theme.hintColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(product.name, style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500), maxLines: 1, overflow: TextOverflow.ellipsis),
                        if (product.sku != null)
                          Text('SKU: ${product.sku}', style: theme.textTheme.bodySmall?.copyWith(fontSize: 10)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            
            // Category
            Expanded(
              flex: 2,
              child: Text(categoryName, style: theme.textTheme.bodySmall),
            ),
            
            // Price
            Expanded(
              flex: 2, 
              child: Text(
                _formatCurrency(product.price), 
                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold, fontFamily: 'Monospace')
              )
            ),
            
            // Stock
            Expanded(
              flex: 2, 
              child: _StockBadge(quantity: product.stockQuantity),
            ),
            
             // Status
            Expanded(
              flex: 1, 
              child: Switch(
                value: product.isActive, 
                onChanged: null, // Read-only in table, edit in detail
                activeColor: Colors.green,
              ),
            ),
            
            // Actions
            const SizedBox(
              width: 48,
              child: Icon(LucideIcons.chevronRight, size: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}

// ==========================================
// MOBILE LIST
// ==========================================
class _MobileProductList extends StatelessWidget {
  final List<Product> products;
  final Map<String, String> categoryMap;
  final Function(Product) onSelectProduct;

  const _MobileProductList({required this.products, required this.categoryMap, required this.onSelectProduct});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final catName = categoryMap[product.categoryId?.toString()] ?? '-';
        return _ProductCard(
          product: product,
          categoryName: catName,
          onTap: () => onSelectProduct(product),
        );
      },
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Product product;
  final String categoryName;
  final VoidCallback onTap;

  const _ProductCard({required this.product, required this.categoryName, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final String? imageUrl = (product.galleryUrls != null && product.galleryUrls!.isNotEmpty)
        ? product.galleryUrls!.first
        : product.imageUrl;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                // Image
                Container(
                  width: 80, height: 80,
                  decoration: BoxDecoration(
                    color: theme.scaffoldBackgroundColor,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: imageUrl != null && imageUrl.isNotEmpty
                      ? Image.network(imageUrl, fit: BoxFit.cover, errorBuilder: (c,o,s) => Icon(LucideIcons.image, size: 24, color: theme.hintColor))
                      : Icon(LucideIcons.image, size: 24, color: theme.hintColor),
                ),
                const SizedBox(width: 16),
                
                // Details
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(product.name, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold), maxLines: 2, overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 4),
                       Text('${categoryName} • SKU: ${product.sku ?? '-'}', style: theme.textTheme.bodySmall),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(_formatCurrency(product.price), style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold, color: theme.primaryColor)),
                          _StockBadge(quantity: product.stockQuantity),
                        ],
                      ),
                    ],
                  ),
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
// SHARED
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

class _StockBadge extends StatelessWidget {
  final int quantity;
  const _StockBadge({required this.quantity});

  @override
  Widget build(BuildContext context) {
    final isLow = quantity < 10 && quantity > 0;
    final isOut = quantity <= 0;
    
    final color = isOut ? Colors.red : (isLow ? Colors.orange : Colors.green);
    final label = isOut ? 'Tükendi' : (isLow ? '$quantity (Kritik)' : '$quantity Adet');
    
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

String _formatCurrency(double value) {
  return '₺${value.toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
}
