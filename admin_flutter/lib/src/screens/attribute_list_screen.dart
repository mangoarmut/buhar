import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/models.dart';
import '../repositories/attribute_repository.dart';
import '../theme/theme_provider.dart';

class AttributeListScreen extends StatefulWidget {
  const AttributeListScreen({super.key});

  @override
  State<AttributeListScreen> createState() => _AttributeListScreenState();
}

class _AttributeListScreenState extends State<AttributeListScreen> {
  final _repository = AttributeRepository();
  List<ProductAttribute> _attributes = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final list = await _repository.getAttributes();
      if (mounted) setState(() => _attributes = list);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _showCreateDialog() async {
    final nameCtrl = TextEditingController();
    final codeCtrl = TextEditingController();

    nameCtrl.addListener(() {
      final slug = nameCtrl.text.toLowerCase().replaceAll(' ', '_').replaceAll(RegExp(r'[^a-z0-9_]'), '');
      codeCtrl.text = slug;
    });

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yeni Özellik Tanımı'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Özellik Adı', hintText: 'Örn: VG/PG Oranı')),
            const SizedBox(height: 12),
            TextField(controller: codeCtrl, decoration: const InputDecoration(labelText: 'Kod (Slug)', hintText: 'vg_pg')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isNotEmpty && codeCtrl.text.isNotEmpty) {
                try {
                  await _repository.createAttribute(nameCtrl.text, codeCtrl.text);
                  Navigator.pop(context);
                  _loadData(); // Refresh
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
                }
              }
            },
            child: const Text('Oluştur'),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddValueDialog(ProductAttribute attribute) async {
    final valCtrl = TextEditingController();
    
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${attribute.name} için Değer Ekle'),
        content: TextField(controller: valCtrl, decoration: const InputDecoration(labelText: 'Değer', hintText: 'Örn: 70/30')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
          ElevatedButton(
            onPressed: () async {
              if (valCtrl.text.isNotEmpty) {
                try {
                  await _repository.createAttributeValue(attribute.id, valCtrl.text);
                  Navigator.pop(context);
                  _loadData();
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
                }
              }
            },
            child: const Text('Ekle'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Ürün Özellikleri', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                ElevatedButton.icon(
                  onPressed: _showCreateDialog,
                  icon: const Icon(LucideIcons.plus, size: 16),
                  label: const Text('Yeni Özellik'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _attributes.isEmpty
                    ? const Center(child: Text('Henüz özellik tanımlanmamış. "Yeni Özellik" butonuyla başlayın.'))
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
                        itemCount: _attributes.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 16),
                        itemBuilder: (context, index) {
                          final attr = _attributes[index];
                          return Card(
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(8),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withOpacity(0.1),
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Icon(LucideIcons.list, color: AppColors.primary, size: 20),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(attr.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                            const SizedBox(height: 2),
                                            Text(attr.code, style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontFamily: 'monospace')),
                                          ],
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(LucideIcons.plusCircle, size: 20),
                                        tooltip: 'Değer Ekle',
                                        onPressed: () => _showAddValueDialog(attr),
                                        color: AppColors.primary,
                                      ),
                                      IconButton(
                                        icon: const Icon(LucideIcons.trash2, size: 20),
                                        tooltip: 'Özelliği Sil',
                                        onPressed: () async {
                                          final confirm = await showDialog<bool>(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: const Text('Özelliği Sil'),
                                              content: Text('${attr.name} özelliğini ve tüm değerlerini silmek istediğinize emin misiniz?'),
                                              actions: [
                                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
                                                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sil', style: TextStyle(color: Colors.red))),
                                              ],
                                            ),
                                          );
                                          
                                          if (confirm == true) {
                                            await _repository.deleteAttribute(attr.id);
                                            _loadData();
                                          }
                                        },
                                        color: Colors.red.withOpacity(0.7),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  const Divider(height: 1),
                                  const SizedBox(height: 16),
                                  if (attr.values.isEmpty)
                                    const Text('Henüz değer girilmemiş.', style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic, fontSize: 13))
                                  else
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: attr.values.map((v) => InputChip(
                                        label: Text(v.value, style: const TextStyle(fontSize: 12)),
                                        backgroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6), side: BorderSide(color: Colors.grey.shade200)),
                                        padding: const EdgeInsets.all(0),
                                        deleteIcon: const Icon(LucideIcons.x, size: 14, color: Colors.grey),
                                        onDeleted: () async {
                                           final confirm = await showDialog<bool>(
                                            context: context,
                                            builder: (context) => AlertDialog(
                                              title: const Text('Değeri Sil'),
                                              content: Text('${v.value} değerini silmek istediğinize emin misiniz?'),
                                              actions: [
                                                TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
                                                TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sil', style: TextStyle(color: Colors.red))),
                                              ],
                                            ),
                                          );
                                          
                                          if (confirm == true) {
                                            await _repository.deleteAttributeValue(v.id);
                                            _loadData();
                                          }
                                        },
                                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      )).toList(),
                                    ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
