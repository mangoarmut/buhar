import 'dart:convert';
import '../theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../services/excel_service.dart';

class UniversalImportDialog extends StatefulWidget {
  final String storeId;
  final ExcelService excelService;

  const UniversalImportDialog({
    super.key, 
    required this.storeId, 
    required this.excelService
  });

  @override
  State<UniversalImportDialog> createState() => _UniversalImportDialogState();
}

class _UniversalImportDialogState extends State<UniversalImportDialog> {
  int _currentStep = 0;
  PlatformFile? _selectedFile;
  List<List<dynamic>> _csvRows = [];
  final Map<String, String> _columnMapping = {};
  bool _isLoading = false;
  String? _errorMessage;
  int _successCount = 0;

  // System Fields Definition
  final Map<String, String> _systemFields = {
    'name': 'Ürün Adı *',
    'sku': 'SKU (Stok Kodu) *',
    'price': 'Satış Fiyatı',
    'stock_quantity': 'Stok Adedi',
    'parent_sku': 'Ana Ürün SKU (Varyasyon)',
    'category_path': 'Kategori (Yol veya Ad)',
    'brand_name': 'Marka',
    'description': 'Açıklama',
    'image_url': 'Görsel URL',
    'variant_type_1': 'Varyasyon Tipi 1',
    'variant_value_1': 'Varyasyon Değeri 1',
    'variant_type_2': 'Varyasyon Tipi 2',
    'variant_value_2': 'Varyasyon Değeri 2',
  };

  Future<void> _pickFile() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['csv', 'txt'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        _selectedFile = result.files.first;
        await _parseCsvPreview();
        setState(() {
          _currentStep = 1; // Move to mapping
        });
      }
    } catch (e) {
      setState(() => _errorMessage = 'Dosya okuma hatası: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _parseCsvPreview() async {
    if (_selectedFile?.bytes == null) return;
    
    try {
      final csvString = utf8.decode(_selectedFile!.bytes!);
      // Use efficient converter
      final rows = const CsvToListConverter().convert(csvString, eol: '\n');
      
      if (rows.isEmpty) throw Exception('Dosya boş.');
      
      setState(() {
        _csvRows = rows;
      });

      _autoMapColumns(rows.first.map((e) => e.toString()).toList());
      
    } catch (e) {
      // Retry with Latin-1 if UTF-8 fails? For now just rethrow
       throw Exception('CSV formatı hatalı: $e');
    }
  }

  void _autoMapColumns(List<String> headers) {
    _columnMapping.clear();
    
    // Naive matching
    for (int i = 0; i < headers.length; i++) {
      final headerOriginal = headers[i];
      final header = headerOriginal.toLowerCase().replaceAll('_', '').replaceAll(' ', '');
      
      // 1. Try to match system/keys directly
      for (var entry in _systemFields.entries) {
        final key = entry.key.replaceAll('_', '');
        final label = entry.value.toLowerCase().replaceAll(' ', '').replaceAll('*', '').replaceAll('(', '').replaceAll(')', '');
        
        if (header.contains(key) || header.contains(label) || label.contains(header)) {
           _columnMapping[headerOriginal] = entry.key;
           break; 
        }
      }
      
      // 2. Specific Aliases
      if (header.contains('baslik') || header.contains('title') || header == 'name') _columnMapping[headerOriginal] = 'name';
      if (header.contains('stokkodu') || header.contains('handle') || header == 'sku') _columnMapping[headerOriginal] = 'sku';
      if (header == 'parent' || header == 'parentsku') _columnMapping[headerOriginal] = 'parent_sku';
      if (header.contains('fiyat') || header.contains('price') || header.contains('regularprice')) _columnMapping[headerOriginal] = 'price';
      if (header.contains('adet') || header.contains('miktar') || header.contains('stock') || header.contains('quantity')) _columnMapping[headerOriginal] = 'stock_quantity';
      if (header.contains('resim') || header.contains('image') || header.contains('src') || header == 'images') _columnMapping[headerOriginal] = 'image_url';
      if (header.contains('aciklama') || header.contains('description') || header == 'desc') {
         if (!header.contains('short')) _columnMapping[headerOriginal] = 'description';
      }

      // 3. Regex for Attributes (WooCommerce style: Attribute 1 name, Attribute 1 value)
      // "Attribute 1 name" -> variant_type_1
      // "Attribute 1 value" -> variant_value_1
      final attrNameReg = RegExp(r'attribute\s*(\d+)\s*name', caseSensitive: false);
      final attrValueReg = RegExp(r'attribute\s*(\d+)\s*value', caseSensitive: false);

      final nMatch = attrNameReg.firstMatch(headerOriginal);
      if (nMatch != null) {
         final num = nMatch.group(1);
         if (num == '1') _columnMapping[headerOriginal] = 'variant_type_1';
         if (num == '2') _columnMapping[headerOriginal] = 'variant_type_2';
      }

      final vMatch = attrValueReg.firstMatch(headerOriginal);
      if (vMatch != null) {
         final num = vMatch.group(1);
         if (num == '1') _columnMapping[headerOriginal] = 'variant_value_1';
         if (num == '2') _columnMapping[headerOriginal] = 'variant_value_2';
      }
    }
  }

  Future<void> _runImport() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Call service
      _successCount = await widget.excelService.importWithMapping(
        rows: _csvRows,
        mapping: _columnMapping,
        storeId: widget.storeId
      );
      
      setState(() {
         _currentStep = 2; // Success step
      });
      
    } catch (e) {
      setState(() => _errorMessage = 'İçe aktarma hatası: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      insetPadding: const EdgeInsets.all(24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 800,
        height: 700,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildHeader(),
            const Divider(height: 32),
            Expanded(
              child: _buildBody(),
            ),
            const Divider(height: 32),
            _buildFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(LucideIcons.wand2, size: 28, color: Theme.of(context).primaryColor),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Evrensel Ürün Aktarma Sihirbazı', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            Text('Adım ${_currentStep + 1}/3: ${_getStepTitle()}', style: TextStyle(color: Colors.grey[600], fontSize: 13)),
          ],
        ),
      ],
    );
  }

  String _getStepTitle() {
    switch (_currentStep) {
      case 0: return 'Dosya Yükle';
      case 1: return 'Sütunları Eşleştir';
      case 2: return 'Sonuç';
      default: return '';
    }
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
             CircularProgressIndicator(),
             SizedBox(height: 16),
             Text('İşleniyor, lütfen bekleyin...')
          ],
        ),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
           mainAxisAlignment: MainAxisAlignment.center,
           children: [
             const Icon(LucideIcons.alertCircle, size: 48, color: Colors.red),
             const SizedBox(height: 16),
             Text(_errorMessage!, style: const TextStyle(color: Colors.red, fontSize: 16), textAlign: TextAlign.center),
             const SizedBox(height: 24),
             ElevatedButton(
               onPressed: () => setState(() => _errorMessage = null),
               child: const Text('Tekrar Dene')
             )
           ],
        ),
      );
    }

    switch (_currentStep) {
      case 0: return _buildStep1Upload();
      case 1: return _buildStep2Mapping();
      case 2: return _buildStep3Result();
      default: return const SizedBox();
    }
  }

  Widget _buildStep1Upload() {
    return Center(
      child: InkWell(
        onTap: _pickFile,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: 400,
          height: 300,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.lightBorder, width: 1),
            borderRadius: BorderRadius.circular(16),
            color: Colors.grey.shade50,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(LucideIcons.uploadCloud, size: 64, color: Colors.grey.shade400),
              const SizedBox(height: 24),
              const Text('CSV Dosyasını Seçin', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              Text('WooCommerce, Shopify veya özel format', style: TextStyle(color: Colors.grey.shade600)),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _pickFile, 
                icon: const Icon(LucideIcons.fileSpreadsheet),
                label: const Text('Dosya Seç'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep2Mapping() {
    if (_csvRows.isEmpty) return const SizedBox();
    final headers = _csvRows.first.map((e) => e.toString()).toList();
    final sampleRow = _csvRows.length > 1 ? _csvRows[1] : List.filled(headers.length, '');

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.blue.shade50,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.blue.shade100)
          ),
          child: Row(
            children: [
              const Icon(LucideIcons.info, color: Colors.blue),
              const SizedBox(width: 12),
              Expanded(child: Text('${_csvRows.length - 1} ürün bulundu. Lütfen sol taraftaki CSV başlıklarını sağdaki sistem alanlarıyla eşleştirin.')),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.separated(
            itemCount: headers.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final header = headers[index];
              final sample = index < sampleRow.length ? sampleRow[index].toString() : '';
              final selectedField = _columnMapping[header];

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                child: Row(
                  children: [
                    // CSV Header & Sample
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(header, style: const TextStyle(fontWeight: FontWeight.bold)),
                          Text(sample, style: TextStyle(color: Colors.grey.shade600, fontSize: 12), maxLines: 1, overflow: TextOverflow.ellipsis),
                        ],
                      ),
                    ),
                    const Icon(LucideIcons.arrowRight, color: Colors.grey, size: 16),
                    const SizedBox(width: 16),
                    // System Mapping
                    Expanded(
                      flex: 3,
                      child: DropdownButtonFormField<String>(
                        value: selectedField,
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                          hintText: 'Yoksay'
                        ),
                        items: [
                          const DropdownMenuItem(value: null, child: Text('Yoksay (İçe aktarma)', style: TextStyle(color: Colors.grey))),
                          ..._systemFields.entries.map((e) => DropdownMenuItem(
                            value: e.key, 
                            child: Text(e.value, style: const TextStyle(fontWeight: FontWeight.w500))
                          ))
                        ],
                        onChanged: (val) {
                          setState(() {
                            if (val == null) {
                              _columnMapping.remove(header);
                            } else {
                              _columnMapping[header] = val;
                            }
                          });
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildStep3Result() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(LucideIcons.checkCircle, size: 80, color: Colors.green),
          const SizedBox(height: 24),
          const Text('İçe Aktarma Tamamlandı!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Text(
            '$_successCount adet ürün başarıyla sisteme eklendi/güncellendi.',
            style: const TextStyle(fontSize: 16),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true), // Return true to refresh
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16)
            ),
            child: const Text('Tamam, Listeye Dön', style: TextStyle(fontSize: 16, color: Colors.white)), 
          )
        ],
      ),
    );
  }

  Widget _buildFooter() {
    if (_currentStep == 2) return const SizedBox(); // No footer on result

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (_currentStep == 0)
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal'))
        else
          OutlinedButton(
            onPressed: () => setState(() => _currentStep--),
            child: const Text('Geri'),
          ),

        if (_currentStep == 1)
          ElevatedButton.icon(
            onPressed: _runImport,
            icon: const Icon(LucideIcons.download),
            label: const Text('İçe Aktarımı Başlat'),
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16)
            ),
          )
      ],
    );
  }
}
