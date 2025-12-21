
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../theme/theme_provider.dart';
import 'attribute_detail_screen.dart';

class AttributeListScreen extends StatefulWidget {
  const AttributeListScreen({super.key});

  @override
  State<AttributeListScreen> createState() => _AttributeListScreenState();
}

class _AttributeListScreenState extends State<AttributeListScreen> {
  final _repo = AttributeRepository();
  List<ProductAttribute> _attributes = [];
  bool _isLoading = true;

  // SPA State
  ProductAttribute? _selectedAttribute;
  bool _isCreating = false;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final data = await _repo.getAttributes();
      if (mounted) {
        setState(() {
          _attributes = data;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    }
  }

  Future<void> _deleteAttribute(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Özelliği Sil'),
        content: const Text('Bu özelliği silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _repo.delete(id);
    }
  }

  void _openDetail([ProductAttribute? attr]) {
    setState(() {
      _selectedAttribute = attr;
      _isCreating = attr == null;
    });
  }

  void _closeDetail({bool refresh = false}) {
    setState(() {
      _selectedAttribute = null;
      _isCreating = false;
    });
    if (refresh) _loadData();
  }

  @override
  Widget build(BuildContext context) {
    if (_isCreating || _selectedAttribute != null) {
      return AttributeDetailScreen(
        attribute: _selectedAttribute,
        onBack: () => _closeDetail(refresh: true),
      );
    }

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Özellik Yönetimi'),
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.plus),
            onPressed: () => _openDetail(),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _attributes.length,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final attr = _attributes[index];
          return Card(
            child: ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(_getIconForType(attr.displayType), color: AppColors.primary),
              ),
              title: Text(attr.name, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Text(
                'Tip: ${_getTypeLabel(attr.displayType)} | Değerler: ${attr.predefinedValues.length} adet',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                   IconButton(
                    icon: const Icon(LucideIcons.edit, size: 20),
                    onPressed: () => _openDetail(attr),
                  ),
                  IconButton(
                    icon: const Icon(LucideIcons.trash2, size: 20, color: Colors.red),
                    onPressed: () => _deleteAttribute(attr.id),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'color': return LucideIcons.palette;
      case 'button': return LucideIcons.mousePointer2; // Pointer icon as proxy for button
      case 'dropdown': return LucideIcons.list;
      default: return LucideIcons.box;
    }
  }
  
  String _getTypeLabel(String type) {
    switch (type) {
      case 'color': return 'Renk Paleti';
      case 'button': return 'Buton Seçimi';
      case 'dropdown': return 'Açılır Liste';
      default: return type;
    }
  }
}
