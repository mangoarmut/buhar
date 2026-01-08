import 'package:flutter/material.dart';
import 'package:buhar_server_client/buhar_server_client.dart';
import '../theme/theme_provider.dart';
import '../theme/app_colors.dart';

class BulkDuplicateDialog extends StatefulWidget {
  final int selectedCount;
  final List<Category> categories;
  final List<Brand> brands;
  final Function(int? categoryId, int? brandId) onDuplicate;

  const BulkDuplicateDialog({
    super.key,
    required this.selectedCount,
    required this.categories,
    required this.brands,
    required this.onDuplicate,
  });

  @override
  State<BulkDuplicateDialog> createState() => _BulkDuplicateDialogState();
}

class _BulkDuplicateDialogState extends State<BulkDuplicateDialog> {
  int? _targetCategoryId;
  int? _targetBrandId;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.selectedCount} Ürünü Kopyala'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Kopyalanacak ürünler için yeni kategori ve/veya marka seçebilirsiniz:'),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>(
              value: _targetCategoryId,
              decoration: const InputDecoration(
                labelText: 'Hedef Kategori (Opsiyonel)',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('Değiştirme (Aynı Kategori)')),
                ...widget.categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
              ],
              onChanged: (val) => setState(() => _targetCategoryId = val),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: _targetBrandId,
              decoration: const InputDecoration(
                labelText: 'Hedef Marka (Opsiyonel)',
                border: OutlineInputBorder(),
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('Değiştirme (Aynı Marka)')),
                ...widget.brands.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name))),
              ],
              onChanged: (val) => setState(() => _targetBrandId = val),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
        ElevatedButton(
          onPressed: () {
            widget.onDuplicate(_targetCategoryId, _targetBrandId);
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Kopyala'),
        ),
      ],
    );
  }
}
