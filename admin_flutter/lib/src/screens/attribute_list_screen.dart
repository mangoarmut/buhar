import '../widgets/widgets.dart';
import '../theme/app_colors.dart';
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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  ProductAttribute? _editingAttribute;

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

  void _openSidePanel([ProductAttribute? attribute]) {
    setState(() => _editingAttribute = attribute);
    _scaffoldKey.currentState?.openEndDrawer();
  }

  void _closeSidePanel() {
    _scaffoldKey.currentState?.closeEndDrawer();
    setState(() => _editingAttribute = null);
  }

  // Bulk Selection
  final Set<String> _selectedIds = {};

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  Future<void> _deleteSelectedAttributes() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Toplu Silme'),
        content: Text('${_selectedIds.length} özelliği silmek istediğinize emin misiniz?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      for (final id in _selectedIds) {
        await _repository.deleteAttribute(id);
      }
      _selectedIds.clear();
      _loadData(); // This refreshes the list
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seçilenler silindi')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.transparent,
      endDrawer: SizedBox(
        width: 450,
        child: _AttributeSidePanel(
          attribute: _editingAttribute,
          onSave: () {
            _loadData();
            _closeSidePanel();
          },
          onClose: _closeSidePanel,
        ),
      ),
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
                  onPressed: () => _openSidePanel(),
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
          // Bulk Action Bar
          if (_selectedIds.isNotEmpty)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                   Text('${_selectedIds.length} seçildi', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                   const Spacer(),
                   IconButton(
                     onPressed: _deleteSelectedAttributes,
                     icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.red),
                     tooltip: 'Seçilileri Sil',
                   ),
                   IconButton(
                     onPressed: () => setState(() => _selectedIds.clear()), 
                     icon: const Icon(LucideIcons.x, size: 18, color: AppColors.primary),
                     tooltip: 'İptal',
                   ),
                ],
              ),
            ),
          
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _attributes.isEmpty
                    ? const Center(child: Text('Henüz özellik tanımlanmamış. "Yeni Özellik" butonuyla başlayın.', style: TextStyle(color: AppColors.slate500)))
                    : ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        itemCount: _attributes.length,
                        separatorBuilder: (c, i) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final attr = _attributes[index];
                          final isSelected = _selectedIds.contains(attr.id);
                          return Container(
                            decoration: BoxDecoration(
                              color: isSelected ? AppColors.primary.withOpacity(0.05) : Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: isSelected ? AppColors.primary : AppColors.lightBorder),
                              boxShadow: [
                                BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
                              ],
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(16),
                              leading: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Checkbox(
                                    value: isSelected,
                                    onChanged: (val) => _toggleSelection(attr.id),
                                    activeColor: AppColors.primary,
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Icon(LucideIcons.list, color: AppColors.primary, size: 24),
                                  ),
                                ],
                              ),
                              title: Text(attr.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(attr.code, style: const TextStyle(color: AppColors.slate500, fontSize: 12, fontFamily: 'monospace')),
                                  const SizedBox(height: 12),
                                  if (attr.values.isEmpty)
                                    const Text('Henüz değer girilmemiş.', style: TextStyle(color: AppColors.slate400, fontStyle: FontStyle.italic, fontSize: 13))
                                  else
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: attr.values.map((v) => Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: Colors.grey.shade50,
                                          borderRadius: BorderRadius.circular(6),
                                          border: Border.all(color: AppColors.lightBorder),
                                        ),
                                        child: Text(v.value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                                      )).toList(),
                                    ),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    icon: const Icon(LucideIcons.pencil, size: 20, color: Colors.grey),
                                    tooltip: 'Düzenle',
                                    onPressed: () => _openSidePanel(attr),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    icon: Icon(LucideIcons.trash2, size: 20, color: Colors.red.shade400),
                                    tooltip: 'Sil',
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

class _AttributeSidePanel extends StatefulWidget {
  final ProductAttribute? attribute;
  final VoidCallback onSave;
  final VoidCallback onClose;

  const _AttributeSidePanel({this.attribute, required this.onSave, required this.onClose});

  @override
  State<_AttributeSidePanel> createState() => _AttributeSidePanelState();
}

class _AttributeSidePanelState extends State<_AttributeSidePanel> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _codeCtrl = TextEditingController();
  final _repository = AttributeRepository();
  bool _isSaving = false;

  final _newValueCtrl = TextEditingController();
  List<AttributeValue> _values = [];

  @override
  void initState() {
    super.initState();
    if (widget.attribute != null) {
      _nameCtrl.text = widget.attribute!.name;
      _codeCtrl.text = widget.attribute!.code;
      _values = List.from(widget.attribute!.values);
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      if (widget.attribute == null) {
        await _repository.createAttribute(_nameCtrl.text, _codeCtrl.text);
      } else {
        await _repository.updateAttribute(widget.attribute!.id, _nameCtrl.text, _codeCtrl.text);
      }
      widget.onSave();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      setState(() => _isSaving = false);
    }
  }

  Future<void> _addValue() async {
    if (_newValueCtrl.text.isEmpty || widget.attribute == null) return;
    try {
      await _repository.createAttributeValue(widget.attribute!.id, _newValueCtrl.text);
      _newValueCtrl.clear();
      _refreshValues();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
    }
  }

  Future<void> _deleteValue(String id) async {
    try {
      await _repository.deleteAttributeValue(id);
      _refreshValues();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
    }
  }

  Future<void> _refreshValues() async {
    try {
      final all = await _repository.getAttributes();
      final current = all.firstWhere((a) => a.id == widget.attribute!.id, orElse: () => widget.attribute!);
      if (mounted) setState(() => _values = current.values);
    } catch (e) {
      // ignore
    }
  }

  @override
  Widget build(BuildContext context) {
    final isNew = widget.attribute == null;

    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
      ),
      child: Column(
        children: [
          // Header
          Container(
             padding: const EdgeInsets.all(24),
             decoration: BoxDecoration(
               color: Colors.white,
               border: Border(bottom: BorderSide(color: AppColors.lightBorder)),
             ),
             child: Row(
               children: [
                 Container(
                   padding: const EdgeInsets.all(8),
                   decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                   child: Icon(isNew ? LucideIcons.plus : LucideIcons.pencil, color: AppColors.primary, size: 20),
                 ),
                 const SizedBox(width: 12),
                 Text(isNew ? 'Yeni Özellik' : 'Özelliği Düzenle', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                 const Spacer(),
                 IconButton(icon: const Icon(LucideIcons.x), onPressed: widget.onClose),
               ],
             ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: _nameCtrl,
                      decoration: const InputDecoration(labelText: 'Özellik Adı', hintText: 'Örn: Renk', border: OutlineInputBorder()),
                      validator: (v) => v!.isEmpty ? 'Gerekli' : null,
                      onChanged: (val) {
                        if (isNew) {
                           _codeCtrl.text = val.toLowerCase().replaceAll(' ', '_').replaceAll(RegExp(r'[^a-z0-9_]'), '');
                        }
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                       controller: _codeCtrl,
                       decoration: const InputDecoration(labelText: 'Kod (Slug)', hintText: 'renk', border: OutlineInputBorder()),
                       validator: (v) => v!.isEmpty ? 'Gerekli' : null,
                    ),
                    
                    if (!isNew) ...[
                      const SizedBox(height: 32),
                      const Text('Değerler', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 12),
                      
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _newValueCtrl,
                              decoration: const InputDecoration(hintText: 'Yeni değer ekle...', border: OutlineInputBorder(), isDense: true),
                              onSubmitted: (_) => _addValue(),
                            ),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            onPressed: _addValue,
                            icon: const Icon(LucideIcons.plus),
                            style: IconButton.styleFrom(
                              backgroundColor: AppColors.primary, 
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      if (_values.isEmpty)
                         const Text('Henüz değer eklenmemiş.', style: TextStyle(color: Colors.grey)),

                      ListView.separated(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _values.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final val = _values[index];
                          return Container(
                            decoration: BoxDecoration(
                              color: Colors.grey.shade50,
                              border: Border.all(color: AppColors.lightBorder),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ListTile(
                              dense: true,
                              title: Text(val.value),
                              trailing: IconButton(
                                icon: const Icon(LucideIcons.trash2, size: 16, color: Colors.grey),
                                onPressed: () => _deleteValue(val.id),
                              ),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          
          // Footer
          Container(
             padding: const EdgeInsets.all(24),
             decoration: BoxDecoration(border: Border(top: BorderSide(color: AppColors.lightBorder))),
             child: Row(
               children: [
                 Expanded(child: OutlinedButton(onPressed: widget.onClose, child: const Text('İptal'))),
                 const SizedBox(width: 12),
                 Expanded(
                   child: ElevatedButton(
                     onPressed: _isSaving ? null : _save,
                     style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                     child: _isSaving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) : const Text('Kaydet'),
                   ),
                 ),
               ],
             ),
          ),
        ],
      ),
    );
  }
}
