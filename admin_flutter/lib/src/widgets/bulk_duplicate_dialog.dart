import 'package:flutter/material.dart';
import '../models/category.dart';
import '../models/brand.dart';
import '../theme/theme_provider.dart';

class BulkDuplicateDialog extends StatefulWidget {
  final int selectedCount;
  final List<Category> categories;
  // Updated callback signature
  final Function(String targetCategoryId, String? targetBrandId, String skuPrefix, bool includeVariants) onDuplicate;

  const BulkDuplicateDialog({
    super.key,
    required this.selectedCount,
    required this.categories,
    required this.onDuplicate,
  });

  @override
  State<BulkDuplicateDialog> createState() => _BulkDuplicateDialogState();
}

class _BulkDuplicateDialogState extends State<BulkDuplicateDialog> {
  String? _selectedCategoryId;
  String _skuSuffix = 'STK'; // Used as Prefix now
  bool _includeVariants = true;
  
  // Optional: Brand override (if we want to change brand too)
  // For now let's keep it simple: just Category change as requested.

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.selectedCount} Ürünü Çoğalt'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Seçilen ürünler yeni bir kategoriye kopyalanarak çoğaltılacaktır. Fiyatlar ve stoklar aynen korunur.',
              style: TextStyle(fontSize: 13, color: Colors.grey),
            ),
            const SizedBox(height: 16),
            
            // Target Category
            DropdownButtonFormField<String>(
              value: _selectedCategoryId,
              decoration: const InputDecoration(
                labelText: 'Hedef Kategori',
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
              ),
              items: widget.categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
              onChanged: (v) => setState(() => _selectedCategoryId = v),
            ),
            
            const SizedBox(height: 16),
            
            // SKU Prefix
            TextFormField(
              initialValue: _skuSuffix, // reusing variable for prefix to minimize diff
              decoration: const InputDecoration(
                labelText: 'Yeni SKU Öneki (Prefix)',
                helperText: 'Otomatik kodlar bu önek ile başlar (Örn: STK-X1Y2)',
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => _skuSuffix = v,
            ),
            

            
            const SizedBox(height: 16),
            
            // Include Variants Checkbox
            CheckboxListTile(
              title: const Text('Varyantları Kopyala'),
              subtitle: const Text('İşaretlenmezse sadece ürünün ana bilgileri kopyalanır. (Aksi halde mg/renk vb. aynen geçer)'),
              value: _includeVariants,
              onChanged: (v) => setState(() => _includeVariants = v ?? true),
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
            ),
            
            const SizedBox(height: 16),
            if (_includeVariants)
              const Text('⚠️ Varyantlar (mg oranları vs) olduğu gibi kopyalanır. Gerekirse daha sonra düzenleyiniz.', 
                style: TextStyle(fontSize: 12, color: Colors.orange, fontStyle: FontStyle.italic)),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
        ElevatedButton(
          onPressed: _selectedCategoryId == null 
              ? null 
              : () => widget.onDuplicate(_selectedCategoryId!, null, _skuSuffix, _includeVariants),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
          child: const Text('Çoğalt'),
        ),
      ],
    );
  }
}
