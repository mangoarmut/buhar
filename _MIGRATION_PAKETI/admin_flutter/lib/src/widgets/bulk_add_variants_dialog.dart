import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/theme_provider.dart';

class BulkAddVariantsDialog extends StatefulWidget {
  final int selectedCount;
  final Function(List<Map<String, dynamic>> variants) onAdd;

  const BulkAddVariantsDialog({
    super.key,
    required this.selectedCount,
    required this.onAdd,
  });

  @override
  State<BulkAddVariantsDialog> createState() => _BulkAddVariantsDialogState();
}

class _BulkAddVariantsDialogState extends State<BulkAddVariantsDialog> {
  // List of variants to add. Each is a Map {name, price, stock}
  final List<Map<String, dynamic>> _variantsToAdd = [];
  
  final _nameCtrl = TextEditingController();
  final _priceCtrl = TextEditingController(); // Price difference or absolute? Usually absolute for variants
  final _stockCtrl = TextEditingController(text: '100');

  void _addToList() {
    if (_nameCtrl.text.isEmpty || _priceCtrl.text.isEmpty) return;
    
    setState(() {
      _variantsToAdd.add({
        'name': _nameCtrl.text,
        'price': double.tryParse(_priceCtrl.text) ?? 0.0,
        'stock': int.tryParse(_stockCtrl.text) ?? 0,
      });
      // Clear for next
      _nameCtrl.clear();
      // _priceCtrl.clear(); // Keep price maybe?
    });
  }

  void _remove(int index) {
    setState(() {
      _variantsToAdd.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('${widget.selectedCount} Ürüne Varyant Ekle'),
      content: SizedBox(
        width: 400,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
               const Text('Seçilen tüm ürünlere aşağıdaki varyantlar eklenecektir.', style: TextStyle(color: Colors.grey)),
               const SizedBox(height: 16),
               
               // Input Area
               Container(
                 padding: const EdgeInsets.all(12),
                 decoration: BoxDecoration(
                   color: Colors.grey.withOpacity(0.1),
                   borderRadius: BorderRadius.circular(8),
                   border: Border.all(color: Colors.grey.withOpacity(0.3)),
                 ),
                 child: Column(
                   children: [
                     TextFormField(
                       controller: _nameCtrl,
                       decoration: const InputDecoration(labelText: 'Varyant Adı (Örn: 3mg)', border: OutlineInputBorder()),
                     ),
                     const SizedBox(height: 8),
                     Row(
                       children: [
                         Expanded(
                           child: TextFormField(
                             controller: _priceCtrl,
                             keyboardType: TextInputType.number,
                             decoration: const InputDecoration(labelText: 'Fiyat', border: OutlineInputBorder()),
                           ),
                         ),
                         const SizedBox(width: 8),
                         Expanded(
                           child: TextFormField(
                             controller: _stockCtrl,
                             keyboardType: TextInputType.number,
                             decoration: const InputDecoration(labelText: 'Stok', border: OutlineInputBorder()),
                           ),
                         ),
                       ],
                     ),
                     const SizedBox(height: 8),
                     SizedBox(
                       width: double.infinity,
                       child: ElevatedButton.icon(
                         onPressed: _addToList,
                         icon: const Icon(LucideIcons.plus, size: 16),
                         label: const Text('Listeye Ekle'),
                         style: ElevatedButton.styleFrom(backgroundColor: Colors.white, foregroundColor: Colors.black),
                       ),
                     )
                   ],
                 ),
               ),
               
               const SizedBox(height: 16),
               const Text('Eklenecek Varyantlar:', style: TextStyle(fontWeight: FontWeight.bold)),
               const SizedBox(height: 8),
               
               if (_variantsToAdd.isEmpty)
                 const Center(child: Padding(padding: EdgeInsets.all(8.0), child: Text('Liste boş'))),
               
               ..._variantsToAdd.asMap().entries.map((entry) {
                 final idx = entry.key;
                 final item = entry.value;
                 return Card(
                   margin: const EdgeInsets.only(bottom: 8),
                   child: ListTile(
                     dense: true,
                     title: Text(item['name']),
                     subtitle: Text('${item['price']} TL | Stok: ${item['stock']}'),
                     trailing: IconButton(
                       icon: const Icon(Icons.close, size: 16, color: Colors.red),
                       onPressed: () => _remove(idx),
                     ),
                   ),
                 );
               }),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
        ElevatedButton(
          onPressed: _variantsToAdd.isEmpty ? null : () => widget.onAdd(_variantsToAdd),
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
          child: const Text('Toplu Ekle'),
        ),
      ],
    );
  }
}

