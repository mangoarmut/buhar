import 'package:flutter/material.dart';
import 'package:buhar_server_client/buhar_server_client.dart';
import '../theme/theme_provider.dart';

class BulkCategoryUpdateDialog extends StatefulWidget {
  final int selectedCount;
  final List<Category> categories;
  final Function(int categoryId) onUpdate; // Changed to int

  const BulkCategoryUpdateDialog({
    super.key,
    required this.selectedCount,
    required this.categories,
    required this.onUpdate,
  });

  @override
  State<BulkCategoryUpdateDialog> createState() => _BulkCategoryUpdateDialogState();
}

class _BulkCategoryUpdateDialogState extends State<BulkCategoryUpdateDialog> {
  int? _selectedCategoryId; // Changed to int

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.selectedCount} Ürün İçin Kategori Değiştir'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Seçili ürünlerin taşınacağı yeni kategoriyi seçin:'),
            const SizedBox(height: 16),
            DropdownButtonFormField<int>( // Changed to int
              value: _selectedCategoryId,
              decoration: const InputDecoration(
                labelText: 'Yeni Kategori',
                border: OutlineInputBorder(),
              ),
              items: widget.categories.map((c) {
                return DropdownMenuItem(
                  value: c.id,
                  child: Text(c.name),
                );
              }).toList(),
              onChanged: (val) => setState(() => _selectedCategoryId = val),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
        ElevatedButton(
          onPressed: _selectedCategoryId == null 
              ? null 
              : () {
                  widget.onUpdate(_selectedCategoryId!);
                  Navigator.pop(context);
                },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Taşı'),
        ),
      ],
    );
  }
}
