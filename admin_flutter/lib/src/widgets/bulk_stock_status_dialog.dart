import 'package:flutter/material.dart';
import '../theme/theme_provider.dart';

class BulkStockStatusDialog extends StatefulWidget {
  final int selectedCount;
  final Function(String status) onUpdate;

  const BulkStockStatusDialog({
    super.key,
    required this.selectedCount,
    required this.onUpdate,
  });

  @override
  State<BulkStockStatusDialog> createState() => _BulkStockStatusDialogState();
}

class _BulkStockStatusDialogState extends State<BulkStockStatusDialog> {
  String _selectedStatus = 'in_stock';

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.selectedCount} Ürün İçin Stok Durumu'),
      content: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Seçili ürünlerin yeni stok durumunu belirleyin:'),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedStatus,
              decoration: const InputDecoration(
                labelText: 'Stok Durumu',
                border: OutlineInputBorder(),
              ),
              items: const [
                DropdownMenuItem(value: 'in_stock', child: Text('Stokta Var (In Stock)')),
                DropdownMenuItem(value: 'out_of_stock', child: Text('Tükendi (Out of Stock)')),
                DropdownMenuItem(value: 'discontinued', child: Text('Satıştan Kaldırıldı')),
              ],
              onChanged: (val) => setState(() => _selectedStatus = val!),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
        ElevatedButton(
          onPressed: () {
            widget.onUpdate(_selectedStatus);
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Güncelle'),
        ),
      ],
    );
  }
}
