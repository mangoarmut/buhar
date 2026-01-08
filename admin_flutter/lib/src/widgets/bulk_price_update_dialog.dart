import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:buhar_server_client/buhar_server_client.dart';
import '../theme/app_colors.dart';

/// Bulk price update dialog with scope selection, percentage/fixed modes, and rounding
class BulkPriceUpdateDialog extends StatefulWidget {
  final List<Product> selectedProducts;
  final int filteredCount;
  final int allStoreCount;
  final Future<List<Product>> Function()? loadFilteredProducts;
  final Future<List<Product>> Function()? loadAllProducts;
  final Function(List<Product> products, double newPrice) onUpdate;

  const BulkPriceUpdateDialog({
    super.key,
    required this.selectedProducts,
    this.filteredCount = 0,
    this.allStoreCount = 0,
    this.loadFilteredProducts,
    this.loadAllProducts,
    required this.onUpdate,
  });

  static Future<void> show(BuildContext context, {
    required List<Product> products,
    int filteredCount = 0,
    int allStoreCount = 0,
    Future<List<Product>> Function()? loadFilteredProducts,
    Future<List<Product>> Function()? loadAllProducts,
    required Function(List<Product>, double) onUpdate,
  }) {
    return showDialog(
      context: context,
      builder: (context) => BulkPriceUpdateDialog(
        selectedProducts: products,
        filteredCount: filteredCount,
        allStoreCount: allStoreCount,
        loadFilteredProducts: loadFilteredProducts,
        loadAllProducts: loadAllProducts,
        onUpdate: onUpdate,
      ),
    );
  }

  @override
  State<BulkPriceUpdateDialog> createState() => _BulkPriceUpdateDialogState();
}

class _BulkPriceUpdateDialogState extends State<BulkPriceUpdateDialog> {
  // Scope
  String _scope = 'selected'; // selected, filtered, all
  
  // Update Mode
  String _mode = 'percent_increase';
  final _valueController = TextEditingController(text: '10');
  
  // Rounding
  bool _enableRounding = true;
  int _roundTo = 5;
  
  bool _isProcessing = false;

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  int get _targetCount {
    switch (_scope) {
      case 'filtered': return widget.filteredCount;
      case 'all': return widget.allStoreCount;
      default: return widget.selectedProducts.length;
    }
  }

  double _calculateNewPrice(double currentPrice) {
    final value = double.tryParse(_valueController.text) ?? 0;
    double newPrice = currentPrice;

    switch (_mode) {
      case 'percent_increase':
        newPrice = currentPrice * (1 + value / 100);
        break;
      case 'percent_decrease':
        newPrice = currentPrice * (1 - value / 100);
        break;
      case 'fixed_increase':
        newPrice = currentPrice + value;
        break;
      case 'fixed_decrease':
        newPrice = currentPrice - value;
        break;
      case 'set_price':
        newPrice = value;
        break;
    }

    if (newPrice < 0) newPrice = 0;

    if (_enableRounding && _roundTo > 0) {
      newPrice = (newPrice / _roundTo).ceil() * _roundTo.toDouble();
    }

    return newPrice;
  }

  Future<void> _applyUpdate() async {
    setState(() => _isProcessing = true);
    
    try {
      List<Product> productsToUpdate;
      
      switch (_scope) {
        case 'filtered':
          if (widget.loadFilteredProducts != null) {
            productsToUpdate = await widget.loadFilteredProducts!();
          } else {
            productsToUpdate = widget.selectedProducts;
          }
          break;
        case 'all':
          // Show confirmation for all store
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (ctx) => AlertDialog(
              title: Row(
                children: [
                  Icon(LucideIcons.alertTriangle, color: Colors.orange),
                  const SizedBox(width: 12),
                  const Text('Dikkat!'),
                ],
              ),
              content: Text(
                '${widget.allStoreCount} ürünün fiyatı güncellenecek.\n\nBu işlem geri alınamaz. Devam etmek istiyor musunuz?',
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('İptal')),
                ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
                  child: const Text('Evet, Devam Et'),
                ),
              ],
            ),
          );
          if (confirmed != true) {
            setState(() => _isProcessing = false);
            return;
          }
          if (widget.loadAllProducts != null) {
            productsToUpdate = await widget.loadAllProducts!();
          } else {
            productsToUpdate = widget.selectedProducts;
          }
          break;
        default:
          productsToUpdate = widget.selectedProducts;
      }
      
      // Apply updates
      for (final product in productsToUpdate) {
        final newPrice = _calculateNewPrice(product.price);
        widget.onUpdate([product], newPrice);
      }
      
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${productsToUpdate.length} ürün fiyatı güncellendi ✅'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isProcessing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    final previewProduct = widget.selectedProducts.isNotEmpty ? widget.selectedProducts.first : null;
    final previewOld = previewProduct?.price ?? 100;
    final previewNew = _calculateNewPrice(previewOld);

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 520,
        padding: const EdgeInsets.all(24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: theme.primaryColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(LucideIcons.tag, color: theme.primaryColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Toplu Fiyat Güncelle', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        Text('$_targetCount ürün etkilenecek', style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
                      ],
                    ),
                  ),
                  IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(LucideIcons.x)),
                ],
              ),
              const SizedBox(height: 20),

              // Scope Selection
              Text('Kapsam', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Column(
                children: [
                  _ScopeOption(
                    label: 'Seçili Ürünler',
                    count: widget.selectedProducts.length,
                    icon: LucideIcons.checkSquare,
                    isSelected: _scope == 'selected',
                    onTap: () => setState(() => _scope = 'selected'),
                  ),
                  if (widget.filteredCount > 0)
                    _ScopeOption(
                      label: 'Filtrelenmiş Ürünler',
                      count: widget.filteredCount,
                      icon: LucideIcons.filter,
                      isSelected: _scope == 'filtered',
                      onTap: () => setState(() => _scope = 'filtered'),
                    ),
                  if (widget.allStoreCount > 0)
                    _ScopeOption(
                      label: 'Tüm Mağaza',
                      count: widget.allStoreCount,
                      icon: LucideIcons.store,
                      isSelected: _scope == 'all',
                      onTap: () => setState(() => _scope = 'all'),
                      isWarning: true,
                    ),
                ],
              ),
              const SizedBox(height: 20),

              // Mode Selection
              Text('Güncelleme Modu', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ModeChip(label: '% Artış', icon: LucideIcons.trendingUp, isSelected: _mode == 'percent_increase', color: Colors.green, onTap: () => setState(() => _mode = 'percent_increase')),
                  _ModeChip(label: '% İndirim', icon: LucideIcons.trendingDown, isSelected: _mode == 'percent_decrease', color: Colors.red, onTap: () => setState(() => _mode = 'percent_decrease')),
                  _ModeChip(label: 'Sabit +', icon: LucideIcons.plus, isSelected: _mode == 'fixed_increase', color: Colors.blue, onTap: () => setState(() => _mode = 'fixed_increase')),
                  _ModeChip(label: 'Sabit -', icon: LucideIcons.minus, isSelected: _mode == 'fixed_decrease', color: Colors.orange, onTap: () => setState(() => _mode = 'fixed_decrease')),
                  _ModeChip(label: 'Fiyat Belirle', icon: LucideIcons.edit3, isSelected: _mode == 'set_price', color: Colors.purple, onTap: () => setState(() => _mode = 'set_price')),
                ],
              ),
              const SizedBox(height: 20),

              // Value Input
              Text(_mode.contains('percent') ? 'Oran (%)' : 'Miktar (₺)', style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              TextField(
                controller: _valueController,
                keyboardType: TextInputType.number,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: _mode.contains('percent') ? '10' : '50',
                  prefixIcon: Icon(_mode.contains('percent') ? LucideIcons.percent : LucideIcons.dollarSign, size: 18),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
              const SizedBox(height: 16),

              // Rounding
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.lightBorder),
                ),
                child: Row(
                  children: [
                    Checkbox(value: _enableRounding, onChanged: (v) => setState(() => _enableRounding = v ?? false)),
                    Text('Yuvarla:', style: theme.textTheme.bodyMedium),
                    const Spacer(),
                    if (_enableRounding) ...[
                      _RoundToggle(value: 5, isSelected: _roundTo == 5, onTap: () => setState(() => _roundTo = 5)),
                      const SizedBox(width: 8),
                      _RoundToggle(value: 10, isSelected: _roundTo == 10, onTap: () => setState(() => _roundTo = 10)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Preview
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.blue.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(LucideIcons.eye, color: Colors.blue, size: 18),
                    const SizedBox(width: 10),
                    Text('Önizleme:', style: theme.textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(width: 8),
                    Text('₺${previewOld.toStringAsFixed(0)}', style: TextStyle(decoration: TextDecoration.lineThrough, color: theme.hintColor)),
                    const Icon(LucideIcons.arrowRight, size: 14, color: Colors.blue),
                    Text('₺${previewNew.toStringAsFixed(0)}', style: TextStyle(fontWeight: FontWeight.bold, color: previewNew > previewOld ? Colors.green : Colors.red)),
                    const Spacer(),
                    Text('${((previewNew - previewOld) / previewOld * 100).toStringAsFixed(1)}%', 
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: previewNew > previewOld ? Colors.green : Colors.red)),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Actions
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isProcessing ? null : () => Navigator.pop(context),
                      child: const Text('İptal'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _isProcessing ? null : _applyUpdate,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _scope == 'all' ? Colors.orange : theme.primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: _isProcessing 
                          ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                          : const Icon(LucideIcons.check, size: 16),
                      label: Text('$_targetCount Ürüne Uygula'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ScopeOption extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;
  final bool isWarning;

  const _ScopeOption({
    required this.label,
    required this.count,
    required this.icon,
    required this.isSelected,
    required this.onTap,
    this.isWarning = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = isWarning ? Colors.orange : theme.primaryColor;
    
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? color : Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Icon(isSelected ? LucideIcons.checkCircle : icon, size: 18, color: isSelected ? color : Colors.grey),
            const SizedBox(width: 10),
            Expanded(child: Text(label, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal))),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? color : Colors.grey.shade200,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text('$count', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.grey.shade700)),
            ),
            if (isWarning) ...[
              const SizedBox(width: 8),
              Icon(LucideIcons.alertTriangle, size: 14, color: Colors.orange),
            ],
          ],
        ),
      ),
    );
  }
}

class _ModeChip extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool isSelected;
  final Color color;
  final VoidCallback onTap;

  const _ModeChip({required this.label, required this.icon, required this.isSelected, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.15) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isSelected ? color : Colors.grey.shade300),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 12, color: isSelected ? color : Colors.grey),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(fontSize: 11, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, color: isSelected ? color : Colors.grey.shade700)),
          ],
        ),
      ),
    );
  }
}

class _RoundToggle extends StatelessWidget {
  final int value;
  final bool isSelected;
  final VoidCallback onTap;

  const _RoundToggle({required this.value, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: isSelected ? theme.primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: isSelected ? theme.primaryColor : Colors.grey.shade300),
        ),
        child: Text('$value₺', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: isSelected ? Colors.white : Colors.grey.shade700)),
      ),
    );
  }
}
