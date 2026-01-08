import 'package:flutter/material.dart';
import 'dart:ui';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:buhar_server_client/buhar_server_client.dart'; // Serverpod
import '../theme/app_colors.dart';

/// Angular Material style inventory table with expandable rows
class InventoryTableView extends StatefulWidget {
  final List<Product> products;
  final Map<String, String> categoryMap;
  final Map<String, String> brandMap;
  final Function(Product) onEdit;
  final Function(Product, int) onUpdateStock;
  final Function(ProductVariant, int) onUpdateVariantStock;
  final bool isLoading;
  
  // Selection support
  final Set<int> selectedIds; // Updated to int
  final Function(int, bool)? onSelectionChanged; // Updated to int

  const InventoryTableView({
    super.key,
    required this.products,
    required this.categoryMap,
    this.brandMap = const {},
    required this.onEdit,
    required this.onUpdateStock,
    required this.onUpdateVariantStock,
    this.isLoading = false,
    this.selectedIds = const {},
    this.onSelectionChanged,
  });

  @override
  State<InventoryTableView> createState() => _InventoryTableViewState();
}

class _InventoryTableViewState extends State<InventoryTableView> {
  int? _expandedProductId; // Updated to int
  final Map<String, TextEditingController> _stockControllers = {};
  final Map<String, TextEditingController> _priceControllers = {};

  @override
  void dispose() {
    _stockControllers.values.forEach((c) => c.dispose());
    _priceControllers.values.forEach((c) => c.dispose());
    super.dispose();
  }

  void _toggleExpand(int productId) { // Updated to int
    setState(() {
      if (_expandedProductId == productId) {
        _expandedProductId = null;
      } else {
        _expandedProductId = productId;
      }
    });
  }

  TextEditingController _getStockController(String id, int initial) {
    if (!_stockControllers.containsKey(id)) {
      _stockControllers[id] = TextEditingController(text: initial.toString());
    }
    return _stockControllers[id]!;
  }

  TextEditingController _getPriceController(String id, double initial) {
    if (!_priceControllers.containsKey(id)) {
      _priceControllers[id] = TextEditingController(text: initial.toStringAsFixed(0));
    }
    return _priceControllers[id]!;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    if (widget.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    
    if (widget.products.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(LucideIcons.package, size: 64, color: theme.hintColor),
            const SizedBox(height: 16),
            Text('Ürün bulunamadı', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('Arama kriterlerinizi değiştirin', style: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor)),
          ],
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.lightBorder),
      ),
      child: Column(
        children: [
          // Table Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: theme.scaffoldBackgroundColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                const SizedBox(width: 48), // Expand button space
                const Expanded(flex: 1, child: _HeaderCell('SKU')),
                const Expanded(flex: 3, child: _HeaderCell('Ürün Adı')),
                const Expanded(flex: 1, child: _HeaderCell('Fiyat')),
                const Expanded(flex: 1, child: _HeaderCell('Stok')),
                const SizedBox(width: 80, child: _HeaderCell('Aktif')),
                const SizedBox(width: 60), // Actions
              ],
            ),
          ),
          
          // Table Rows
          Expanded(
            child: ListView.builder(
              itemCount: widget.products.length,
              itemBuilder: (context, index) {
                final product = widget.products[index];
                final isExpanded = _expandedProductId == product.id;
                final isSelected = widget.selectedIds.contains(product.id!);
                
                return Column(
                  children: [
                    // Main Row
                    MouseRegion(
                      cursor: SystemMouseCursors.click,
                      child: GestureDetector(
                        onTap: () => _toggleExpand(product.id!),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 150),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: isSelected 
                                ? theme.primaryColor.withOpacity(0.08)
                                : (isExpanded ? theme.primaryColor.withOpacity(0.04) : Colors.transparent),
                            border: Border(bottom: BorderSide(color: theme.dividerColor.withOpacity(0.15))),
                          ),
                        child: Row(
                          children: [
                            // Selection Checkbox
                            if (widget.onSelectionChanged != null)
                              Checkbox(
                                value: isSelected,
                                onChanged: (v) => widget.onSelectionChanged!(product.id!, v ?? false),
                              ),
                            // Expand Icon
                            AnimatedRotation(
                              turns: isExpanded ? 0.25 : 0,
                              duration: const Duration(milliseconds: 200),
                              child: Icon(LucideIcons.chevronRight, size: 18, color: theme.hintColor),
                            ),
                            const SizedBox(width: 12),
                            
                            // Product Image
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                color: AppColors.lightBorder,
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                                  ? Image.network(product.imageUrl!, fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Icon(LucideIcons.image, color: theme.hintColor))
                                  : Icon(LucideIcons.image, color: theme.hintColor),
                            ),
                            const SizedBox(width: 12),
                            
                            // SKU
                            Expanded(
                              flex: 1,
                              child: Text(
                                product.sku ?? '-',
                                style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
                              ),
                            ),
                            
                            // Product Name
                            Expanded(
                              flex: 3,
                              child: Text(
                                product.name,
                                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            
                            // Price
                            Expanded(
                              flex: 1,
                              child: Text(
                                '₺${product.price.toStringAsFixed(0)}',
                                style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                              ),
                            ),
                            
                            // Stock
                            Expanded(
                              flex: 1,
                            child: _StockBadge(stock: product.stockQuantity),
                            ),
                            
                            // Active Status
                            SizedBox(
                              width: 80,
                              child: product.isActive
                                  ? Icon(LucideIcons.check, color: Colors.green, size: 20)
                                  : Icon(LucideIcons.x, color: Colors.red, size: 20),
                            ),
                            
                            // Actions
                            SizedBox(
                              width: 60,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: Icon(isExpanded ? LucideIcons.chevronUp : LucideIcons.chevronDown, size: 18),
                                    onPressed: () => _toggleExpand(product.id!),
                                    tooltip: isExpanded ? 'Kapat' : 'Düzenle',
                                    padding: EdgeInsets.zero,
                                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        ),
                      ),
                    ),
                    
                    // Expanded Edit Panel
                    AnimatedCrossFade(
                      firstChild: const SizedBox.shrink(),
                      secondChild: isExpanded ? _buildExpandedPanel(product) : const SizedBox(), // Only build if expanded to check nulls
                      crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 200),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpandedPanel(Product product) {
    final theme = Theme.of(context);
    final hasVariants = product.variants != null && product.variants!.isNotEmpty;
    // Use String key for controller map (id.toString())
    final stockController = _getStockController(product.id.toString(), product.stockQuantity);
    final priceController = _getPriceController(product.id.toString(), product.price);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        border: Border(bottom: BorderSide(color: theme.dividerColor, width: 2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Product Image
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: AppColors.lightBorder,
              border: Border.all(color: theme.dividerColor),
            ),
            clipBehavior: Clip.antiAlias,
            child: product.imageUrl != null && product.imageUrl!.isNotEmpty
                ? Image.network(product.imageUrl!, fit: BoxFit.cover)
                : Center(child: Icon(LucideIcons.image, size: 48, color: theme.hintColor)),
          ),
          const SizedBox(width: 24),
          
          // Edit Form
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Row 1: Name, SKU
                Row(
                  children: [
                    Expanded(flex: 3, child: _FormField(label: 'Ürün Adı', value: product.name, readOnly: true)),
                    const SizedBox(width: 16),
                    Expanded(flex: 1, child: _FormField(label: 'SKU', value: product.sku ?? '-', readOnly: true)),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _FormField(
                        label: 'Kategori',
                        value: widget.categoryMap[product.categoryId?.toString()] ?? '-',
                        readOnly: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                
                // Variant Stocks Section (if has variants)
                if (hasVariants) ...[
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.lightBorder),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(LucideIcons.layers, size: 16, color: theme.primaryColor),
                            const SizedBox(width: 8),
                            Text('Varyasyon Stokları', 
                                style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                              decoration: BoxDecoration(
                                color: theme.primaryColor.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                'Toplam: ${product.stockQuantity}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: theme.primaryColor,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        // Variant list
                        Wrap(
                          spacing: 12,
                          runSpacing: 12,
                          children: product.variants!.where((v) => v.isActive).map((variant) {
                            final varController = _getStockController('var_${variant.id}', variant.stockQuantity);
                            return Container(
                              width: 180,
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: theme.scaffoldBackgroundColor,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.lightBorder),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(variant.name, 
                                      style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
                                      maxLines: 1, overflow: TextOverflow.ellipsis),
                                  if (variant.sku != null)
                                    Text(variant.sku!, 
                                        style: theme.textTheme.labelSmall?.copyWith(color: theme.hintColor)),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: TextField(
                                          controller: varController,
                                          keyboardType: TextInputType.number,
                                          decoration: InputDecoration(
                                            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                                            isDense: true,
                                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(6)),
                                            enabledBorder: OutlineInputBorder(
                                              borderRadius: BorderRadius.circular(6),
                                              borderSide: BorderSide(color: theme.primaryColor),
                                            ),
                                          ),
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      IconButton(
                                        onPressed: () {
                                          final newQty = int.tryParse(varController.text) ?? variant.stockQuantity;
                                          widget.onUpdateVariantStock(variant, newQty);
                                        },
                                        icon: Icon(LucideIcons.check, size: 16, color: Colors.green),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                                        tooltip: 'Kaydet',
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Info: Main stock is auto-calculated
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(LucideIcons.info, size: 16, color: Colors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Ana ürün stoğu varyasyon toplamına göre otomatik hesaplanır.',
                            style: theme.textTheme.bodySmall?.copyWith(color: Colors.blue),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  // No variants - show single stock field
                  Row(
                    children: [
                      /* Expanded(
                        child: _FormField(
                          label: 'Marka',
                          value: widget.brandMap[product.brandId] ?? '-',
                          readOnly: true,
                        ),
                      ), // Removed Brand */
                      const SizedBox(width: 16),
                      Expanded(
                        child: _EditableField(
                          label: 'Fiyat (₺)',
                          controller: priceController,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _EditableField(
                          label: 'Stok',
                          controller: stockController,
                          keyboardType: TextInputType.number,
                          highlight: true,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 20),
                
                // Actions
                Row(
                  children: [
                    TextButton.icon(
                      onPressed: () => widget.onEdit(product),
                      icon: const Icon(LucideIcons.externalLink, size: 16),
                      label: const Text('Detay'),
                    ),
                    const Spacer(),
                    TextButton(
                      onPressed: () => _toggleExpand(product.id!),
                      child: const Text('İptal'),
                    ),
                    if (!hasVariants) ...[
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: () {
                          final newStock = int.tryParse(stockController.text) ?? product.stockQuantity;
                          widget.onUpdateStock(product, newStock);
                          _toggleExpand(product.id!);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: theme.primaryColor,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text('Güncelle'),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderCell extends StatelessWidget {
  final String text;
  const _HeaderCell(this.text);

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelSmall?.copyWith(
        fontWeight: FontWeight.w600,
        color: Theme.of(context).hintColor,
        letterSpacing: 0.5,
      ),
    );
  }
}

class _StockBadge extends StatelessWidget {
  final int stock;
  const _StockBadge({required this.stock});

  @override
  Widget build(BuildContext context) {
    Color color;
    String label;
    
    if (stock <= 0) {
      color = Colors.red;
      label = 'Tükendi';
    } else if (stock <= 10) {
      color = Colors.orange;
      label = 'Kritik';
    } else {
      color = Colors.green;
      label = 'Yeterli';
    }
    
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Dot indicator
        Container(
          width: 6,
          height: 6,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        // Stock number with tabular figures
        Text(
          stock.toString().padLeft(3),
          style: TextStyle(
            fontWeight: FontWeight.w600, 
            color: color,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
        const SizedBox(width: 8),
        // Status label pill
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            label,
            style: TextStyle(fontSize: 10, color: color, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}

class _FormField extends StatelessWidget {
  final String label;
  final String value;
  final bool readOnly;

  const _FormField({required this.label, required this.value, this.readOnly = false});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.hintColor)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: readOnly ? theme.scaffoldBackgroundColor : theme.cardColor,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Text(value, style: theme.textTheme.bodyMedium),
        ),
      ],
    );
  }
}

class _EditableField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final TextInputType keyboardType;
  final bool highlight;

  const _EditableField({
    required this.label,
    required this.controller,
    this.keyboardType = TextInputType.text,
    this.highlight = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.labelSmall?.copyWith(color: theme.hintColor)),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: highlight ? theme.primaryColor : theme.dividerColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: highlight ? theme.primaryColor : theme.dividerColor, width: highlight ? 2 : 1),
            ),
            filled: true,
            fillColor: theme.cardColor,
          ),
        ),
      ],
    );
  }
}
