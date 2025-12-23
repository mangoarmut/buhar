import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';

class ProductVariationGenerator extends StatefulWidget {
  final Function(List<Map<String, dynamic>>) onGenerate;

  const ProductVariationGenerator({Key? key, required this.onGenerate}) : super(key: key);

  @override
  State<ProductVariationGenerator> createState() => _ProductVariationGeneratorState();
}

class _ProductVariationGeneratorState extends State<ProductVariationGenerator> {
  // Option Structure: {"name": "Color", "values": ["Red", "Blue"]}
  final List<Map<String, dynamic>> _options = [];
  
  // Generated Variants Preview
  List<Map<String, dynamic>> _previewVariants = [];
  
  // Bulk Edit Controllers
  final _bulkPriceController = TextEditingController();
  final _bulkStockController = TextEditingController();
  final _bulkSkuPrefixController = TextEditingController(); // To auto-generate SKUs

  void _addOption() {
    setState(() {
      _options.add({
        'name': '',
        'values': <String>[],
        'controller': TextEditingController(), // For value input
      });
    });
  }

  void _removeOption(int index) {
    setState(() {
      _options.removeAt(index);
      _generatePreview(); // Auto regenerate
    });
  }

  void _addValue(int optionIndex, String value) {
    if (value.trim().isEmpty) return;
    if (_options[optionIndex]['values'].contains(value.trim())) return;

    setState(() {
      _options[optionIndex]['values'].add(value.trim());
      (_options[optionIndex]['controller'] as TextEditingController).clear();
      _generatePreview(); // Auto regenerate
    });
  }

  void _removeValue(int optionIndex, String value) {
    setState(() {
      _options[optionIndex]['values'].remove(value);
      _generatePreview(); // Auto regenerate
    });
  }

  void _generatePreview() {
    if (_options.isEmpty || _options.any((o) => (o['values'] as List).isEmpty)) {
      setState(() => _previewVariants = []);
      return;
    }

    // Cartesian Product Logic
    List<Map<String, dynamic>> combinations = [{}];

    for (var option in _options) {
      final String optName = option['name'].toString().trim();
      final List<String> optValues = option['values'];
      
      if (optName.isEmpty || optValues.isEmpty) continue;

      List<Map<String, dynamic>> newCombinations = [];
      for (var existing in combinations) {
        for (var val in optValues) {
          final newMap = Map<String, dynamic>.from(existing);
          newMap[optName] = val; // Store as "Color": "Red"
          newCombinations.add(newMap);
        }
      }
      combinations = newCombinations;
    }

    // Convert to Preview Models
    setState(() {
      _previewVariants = combinations.map((combo) {
        // Generate Name
        final name = combo.values.join(' / ');
        return {
          'name': name,
          'options': combo,
          'price': 0.0,
          'stock': 0,
          'sku': '', 
          'is_active': true,
        };
      }).toList();
    });
  }

  void _applyBulkEdit() {
    final price = double.tryParse(_bulkPriceController.text);
    final stock = int.tryParse(_bulkStockController.text);
    final skuPrefix = _bulkSkuPrefixController.text.trim();

    setState(() {
      for (var v in _previewVariants) {
        if (price != null) v['price'] = price;
        if (stock != null) v['stock'] = stock;
        if (skuPrefix.isNotEmpty) {
           // Generate nice SKU: PREFIX-RED-S
           final suffix = (v['options'] as Map).values
               .map((e) => e.toString().toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), ''))
               .join('-');
           v['sku'] = '$skuPrefix-$suffix';
        }
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Toplu düzenleme uygulandı')),
    );
  }

  void _confirmGeneration() {
    // Validate
    if (_previewVariants.isEmpty) return;
    
    // Transform options map if needed (ensure standardized keys usually)
    // But ProductVariant supports standardized JSON options.
    
    widget.onGenerate(_previewVariants);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
             mainAxisAlignment: MainAxisAlignment.spaceBetween,
             children: [
               const Text('Varyasyon Oluşturucu', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
               OutlinedButton.icon(
                 onPressed: _addOption,
                 icon: const Icon(LucideIcons.plus, size: 16),
                 label: const Text('Seçenek Ekle'),
               )
             ],
          ),
          const SizedBox(height: 16),
          if (_options.isEmpty)
             const Padding(
               padding: EdgeInsets.all(16.0),
               child: Center(child: Text('Varyasyon seçeneği ekleyerek başlayın (Örn: Renk, Beden).', style: TextStyle(color: Colors.grey))),
             ),

          // Options List
          ...List.generate(_options.length, (index) {
             final opt = _options[index];
             return Container(
               margin: const EdgeInsets.only(bottom: 16),
               padding: const EdgeInsets.all(12),
               decoration: BoxDecoration(
                 color: Colors.grey.shade50,
                 borderRadius: BorderRadius.circular(8),
                 border: Border.all(color: Colors.grey.shade200),
               ),
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Row(
                     children: [
                       Expanded(
                         flex: 2,
                         child: TextFormField(
                           initialValue: opt['name'],
                           decoration: const InputDecoration(labelText: 'Seçenek Adı (Örn: Renk)', isDense: true, border: OutlineInputBorder()),
                           onChanged: (v) {
                             opt['name'] = v;
                             // Don't auto-generate on every char of name, maybe just on focus lost? 
                             // But name changes keys.
                             // For simplicity, wait for refresh.
                           },
                           onFieldSubmitted: (_) => _generatePreview(),
                         ),
                       ),
                       const SizedBox(width: 12),
                       IconButton(icon: const Icon(LucideIcons.trash2, color: Colors.red), onPressed: () => _removeOption(index))
                     ],
                   ),
                   const SizedBox(height: 12),
                   Text('Seçenek Değerleri:', style: TextStyle(fontSize: 12, color: Colors.grey.shade700)),
                   const SizedBox(height: 8),
                   Wrap(
                     spacing: 8,
                     runSpacing: 8,
                     crossAxisAlignment: WrapCrossAlignment.center,
                     children: [
                       ...(opt['values'] as List<String>).map((val) => Chip(
                         label: Text(val),
                         onDeleted: () => _removeValue(index, val),
                         backgroundColor: Colors.white,
                         side: BorderSide(color: Colors.grey.shade300),
                       )),
                       SizedBox(
                         width: 120,
                         child: TextField(
                           controller: opt['controller'],
                           decoration: const InputDecoration(
                             hintText: 'Değer yazıp Enter',
                             isDense: true,
                             contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                             border: OutlineInputBorder(),
                           ),
                           onSubmitted: (v) => _addValue(index, v),
                         ),
                       )
                     ],
                   )
                 ],
               ),
             );
          }),

          if (_previewVariants.isNotEmpty) ...[
            const Divider(height: 32),
            const Text('Toplu Düzenleme (Bulk Edit)', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _bulkSkuPrefixController,
                    decoration: const InputDecoration(labelText: 'SKU Öneki (Örn: NIKE-TSHIRT)', isDense: true, border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _bulkPriceController,
                    decoration: const InputDecoration(labelText: 'Fiyat', isDense: true, border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _bulkStockController,
                    decoration: const InputDecoration(labelText: 'Stok', isDense: true, border: OutlineInputBorder()),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _applyBulkEdit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueGrey,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16)
                  ),
                  child: const Text('Uygula'),
                )
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Önizleme: ${_previewVariants.length} varyasyon', style: const TextStyle(fontWeight: FontWeight.bold)),
                ElevatedButton.icon(
                  onPressed: _confirmGeneration,
                  icon: const Icon(LucideIcons.check),
                  label: const Text('Varyasyonları Ekle'),
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green, foregroundColor: Colors.white),
                )
              ],
            ),
            const SizedBox(height: 12),
            Container(
              height: 300,
              decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300)),
              child: SingleChildScrollView(
                child: DataTable(
                  columns: const [
                     DataColumn(label: Text('Ad')),
                     DataColumn(label: Text('SKU')),
                     DataColumn(label: Text('Fiyat')),
                     DataColumn(label: Text('Stok')),
                  ],
                  rows: _previewVariants.map((v) {
                    return DataRow(cells: [
                      DataCell(Text(v['name'] ?? '-')),
                      DataCell(Text(v['sku'] ?? '-')),
                      DataCell(Text('₺${v['price']}')),
                      DataCell(Text(v['stock'].toString())),
                    ]);
                  }).toList(),
                ),
              ),
            ),
          ]
        ],
      ),
    );
  }
}
