import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/product.dart';
import '../models/product_variant.dart';
import '../theme/app_colors.dart';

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
    return Column(
      children: [
        // Header Row
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
          ),
          child: Row(
            children: [
              Expanded(flex: 3, child: _HeaderCell('ÜRÜN', icon: LucideIcons.box)),
              Expanded(flex: 2, child: _HeaderCell('KATEGORİ', icon: LucideIcons.folder)),
              Expanded(flex: 2, child: _HeaderCell('STOK', icon: LucideIcons.barChart)),
              Expanded(flex: 2, child: _HeaderCell('FİYAT', icon: LucideIcons.dollarSign)),
              Expanded(flex: 1, child: _HeaderCell('DURUM', icon: LucideIcons.activity)),
              const SizedBox(width: 48), // Action column spacer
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
                categoryName: categoryMap[products[index].categoryId] ?? '-',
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

class _HeaderCell extends StatelessWidget {
  final String title;
  final IconData icon;
  
  const _HeaderCell(this.title, {required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 14, color: Colors.grey.shade500),
        const SizedBox(width: 8),
        Text(title, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.grey.shade600)),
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
    
    return Column(
      children: [
        // Main Row
        InkWell(
          onTap: hasVariants ? () => setState(() => _isExpanded = !_isExpanded) : null,
          hoverColor: Colors.grey.shade50,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
            ),
            child: Row(
              children: [
                // Product Info
                Expanded(
                  flex: 3,
                  child: Row(
                    children: [
                      if (hasVariants)
                         Icon(_isExpanded ? LucideIcons.chevronDown : LucideIcons.chevronRight, size: 16, color: Colors.grey),
                      if (!hasVariants) const SizedBox(width: 16),
                      const SizedBox(width: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: p.imageUrl != null 
                            ? Image.network(p.imageUrl!, width: 40, height: 40, fit: BoxFit.cover)
                            : Container(width: 40, height: 40, color: Colors.grey.shade100, child: const Icon(LucideIcons.image, size: 20, color: Colors.grey)),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(p.name, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13), maxLines: 1, overflow: TextOverflow.ellipsis),
                            Text(p.sku, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                // Category
                Expanded(flex: 2, child: Text(widget.categoryName, style: TextStyle(color: Colors.grey.shade700, fontSize: 13))),
                
                // Stock
                Expanded(
                  flex: 2,
                  child: hasVariants 
                      ? Text('${p.variants!.length} Varyant', style: const TextStyle(fontSize: 12, color: Colors.blue))
                      : _StockIndicator(quantity: p.stockQuantity, threshold: p.lowStockThreshold),
                ),
                
                // Price
                Expanded(flex: 2, child: Text('${p.price.toStringAsFixed(2)} ₺', style: const TextStyle(fontWeight: FontWeight.w500, fontFamily: 'Monospace'))),
                
                // Status
                Expanded(flex: 1, child: _StatusChip(isActive: p.isActive)),
                
                // Actions
                SizedBox(
                  width: 48,
                  child: IconButton(
                    icon: const Icon(LucideIcons.edit3, size: 16),
                    onPressed: widget.onEdit,
                    color: Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ),
        ),
        
        // Variants Expansion
        if (_isExpanded && hasVariants)
          Container(
            color: Colors.grey.shade50,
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
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 80), // Indent
          Expanded(
            flex: 3,
            child: Row(
              children: [
                const Icon(LucideIcons.cornerDownRight, size: 14, color: Colors.grey),
                const SizedBox(width: 8),
                Text(variant.name, style: const TextStyle(fontSize: 13)),
                const SizedBox(width: 8),
                Text(variant.sku, style: TextStyle(fontSize: 11, color: Colors.grey.shade400)),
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
                ? Text('${variant.price!.toStringAsFixed(2)} ₺', style: TextStyle(fontSize: 12, color: Colors.grey.shade700))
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
    Color color = quantity == 0 ? Colors.red : (quantity <= threshold ? Colors.orange : Colors.green);
    double percent = (quantity / 50).clamp(0.0, 1.0); // Assume 50 is max visual
    
    return Row(
      children: [
        SizedBox(
          width: 30, 
          child: Text('$quantity', style: TextStyle(fontWeight: FontWeight.bold, fontSize: isSmall ? 12 : 13))
        ),
        Expanded(
          child: Container(
            height: 4,
            margin: const EdgeInsets.only(right: 16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(2),
              child: LinearProgressIndicator(
                value: percent,
                backgroundColor: color.withOpacity(0.1),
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
        color: isActive ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: isActive ? Colors.green.shade100 : Colors.red.shade100),
      ),
      child: Text(
        isActive ? 'Aktif' : 'Pasif',
        style: TextStyle(
          color: isActive ? Colors.green.shade700 : Colors.red.shade700,
          fontSize: isSmall ? 10 : 11,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
