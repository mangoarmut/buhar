import 'package:flutter/material.dart';
import '../theme/theme_provider.dart';

class BulkPriceUpdateDialog extends StatefulWidget {
  final int selectedCount;
  final Function(String type, double value, int rounding) onUpdate;

  const BulkPriceUpdateDialog({
    super.key,
    required this.selectedCount,
    required this.onUpdate,
  });

  @override
  State<BulkPriceUpdateDialog> createState() => _BulkPriceUpdateDialogState();
}

class _BulkPriceUpdateDialogState extends State<BulkPriceUpdateDialog> {
  String _type = 'percent'; // 'percent' or 'fixed'
  String _action = 'increase'; // 'increase' or 'decrease'
  final _valueCtrl = TextEditingController();
  int _rounding = 0; // 0, 10, 50, 100

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.selectedCount} Ürün İçin Fiyat Güncelleme'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Action Type
            DropdownButtonFormField<String>(
              value: _type,
              decoration: const InputDecoration(labelText: 'İşlem Tipi'),
              items: const [
                DropdownMenuItem(value: 'percent', child: Text('Yüzde (%)')),
                DropdownMenuItem(value: 'fixed', child: Text('Sabit Tutar (TL)')),
              ],
              onChanged: (v) => setState(() => _type = v!),
            ),
            const SizedBox(height: 16),
            
            // Direction
            DropdownButtonFormField<String>(
              value: _action,
              decoration: const InputDecoration(labelText: 'Yön'),
              items: const [
                DropdownMenuItem(value: 'increase', child: Text('Artır (Zam)')),
                DropdownMenuItem(value: 'decrease', child: Text('Azalt (İndirim)')),
              ],
              onChanged: (v) => setState(() => _action = v!),
            ),
             const SizedBox(height: 16),

            // Value
            TextField(
              controller: _valueCtrl,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: _type == 'percent' ? 'Oran (%)' : 'Tutar (TL)',
                border: const OutlineInputBorder(),
              ),
            ),
             const SizedBox(height: 16),
             
             // Rounding
             DropdownButtonFormField<int>(
              value: _rounding,
              decoration: const InputDecoration(labelText: 'Yuvarlama'),
              items: const [
                DropdownMenuItem(value: 0, child: Text('Yuvarlama Yok (Kuruşlu)')),
                DropdownMenuItem(value: 1, child: Text('Tam Sayıya Yuvarla (.00)')),
                DropdownMenuItem(value: 10, child: Text('10 TL ve katları')),
                DropdownMenuItem(value: 50, child: Text('50 TL ve katları')),
                DropdownMenuItem(value: 100, child: Text('100 TL ve katları')),
              ],
              onChanged: (v) => setState(() => _rounding = v!),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
        ElevatedButton(
          onPressed: () {
            final val = double.tryParse(_valueCtrl.text);
            if (val == null) return;
            
            // If decreasing, we might pass negative value or handle in repo.
            // Let's pass signed value to repo.
            final finalVal = _action == 'decrease' ? -val : val;
            
            widget.onUpdate(_type, finalVal, _rounding);
            Navigator.pop(context);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
          ),
          child: const Text('Uygula'),
        ),
      ],
    );
  }
}
