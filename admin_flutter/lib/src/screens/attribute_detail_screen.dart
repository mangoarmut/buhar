
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../theme/theme_provider.dart';
import '../widgets/admin_layout.dart';
import 'dashboard_screen.dart';

class AttributeDetailScreen extends StatefulWidget {
  final ProductAttribute? attribute;
  final VoidCallback onBack;

  const AttributeDetailScreen({super.key, this.attribute, required this.onBack});

  @override
  State<AttributeDetailScreen> createState() => _AttributeDetailScreenState();
}

class _AttributeDetailScreenState extends State<AttributeDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _repo = AttributeRepository();

  late TextEditingController _nameController;
  late TextEditingController _slugController;
  String _displayType = 'dropdown';
  List<AttributeValue> _values = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final attr = widget.attribute;
    _nameController = TextEditingController(text: attr?.name);
    _slugController = TextEditingController(text: attr?.slug);
    _displayType = attr?.displayType ?? 'dropdown';
    _values = List.from(attr?.predefinedValues ?? []);

    _nameController.addListener(() {
      if (widget.attribute == null) {
        _slugController.text = _slugify(_nameController.text);
      }
    });
  }

  String _slugify(String text) {
    return text.toLowerCase()
        .replaceAll('ç', 'c').replaceAll('ğ', 'g').replaceAll('ı', 'i')
        .replaceAll('ö', 'o').replaceAll('ş', 's').replaceAll('ü', 'u')
        .replaceAll(RegExp(r'[^a-z0-9]'), '-')
        .replaceAll(RegExp(r'-+'), '-')
        .replaceAll(RegExp(r'^-|-$'), '');
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
      final data = {
        'name': _nameController.text,
        'slug': _slugController.text,
        'display_type': _displayType,
        'predefined_values': _values.map((e) => e.toJson()).toList(),
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (widget.attribute == null) {
        await _repo.create(data);
      } else {
        await _repo.update(widget.attribute!.id, data);
      }

      if (mounted) widget.onBack();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _addValue() {
    showDialog(
      context: context,
      builder: (context) => _ValueDialog(
        displayType: _displayType,
        onSave: (val) {
          setState(() => _values.add(val));
        },
      ),
    );
  }

  void _editValue(int index) {
    showDialog(
      context: context,
      builder: (context) => _ValueDialog(
        initialValue: _values[index],
        displayType: _displayType,
        onSave: (val) {
          setState(() {
            _values[index] = val;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Embedded View
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: widget.onBack,
                  icon: const Icon(LucideIcons.arrowLeft, size: 20),
                  style: IconButton.styleFrom(
                    backgroundColor: Theme.of(context).cardColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Theme.of(context).dividerColor)),
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  widget.attribute == null ? 'Yeni Özellik' : 'Özelliği Düzenle', 
                  style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)
                ),
                const Spacer(),
                ElevatedButton.icon(
                  onPressed: _isSaving ? null : _save,
                  icon: _isSaving 
                      ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : const Icon(LucideIcons.save, size: 16),
                  label: const Text('Kaydet'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const SizedBox(height: 24),
              _buildSectionTitle('Temel Bilgiler'),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Özellik Adı (Örn: Renk, Beden)'),
                validator: (v) => v?.isEmpty == true ? 'Zorunlu' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _slugController,
                decoration: const InputDecoration(labelText: 'Slug (URL/Kod)'),
                readOnly: widget.attribute != null, // Lock slug on edit
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _displayType,
                decoration: const InputDecoration(labelText: 'Görünüm Tipi'),
                items: const [
                  DropdownMenuItem(value: 'dropdown', child: Text('Açılır Liste (Dropdown)')),
                  DropdownMenuItem(value: 'button', child: Text('Buton Seçimi')),
                  DropdownMenuItem(value: 'color', child: Text('Renk Paleti')),
                ],
                onChanged: (v) => setState(() => _displayType = v!),
              ),
              
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildSectionTitle('Değerler (${_values.length})'),
                  ElevatedButton.icon(
                    onPressed: _addValue,
                    icon: const Icon(LucideIcons.plus, size: 16),
                    label: const Text('Değer Ekle'),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_values.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text('Henüz değer eklenmemiş.', style: TextStyle(color: Colors.grey)),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _values.length,
                  separatorBuilder: (_, __) => const Divider(),
                  itemBuilder: (context, index) {
                    final val = _values[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: _displayType == 'color' && val.hex != null
                        ? Container(
                            width: 24, height: 24,
                            decoration: BoxDecoration(
                              color: _parseColor(val.hex!),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.grey.shade300),
                            ),
                          )
                        : const Icon(LucideIcons.circle, size: 12),
                      title: Text(val.value),
                      subtitle: val.hex != null ? Text(val.hex!) : null,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(LucideIcons.edit, size: 18),
                            onPressed: () => _editValue(index),
                          ),
                          IconButton(
                            icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.red),
                            onPressed: () => setState(() => _values.removeAt(index)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold));
  }

  Color _parseColor(String hex) {
    try {
      return Color(int.parse(hex.replaceAll('#', '0xFF')));
    } catch (_) {
      return Colors.transparent;
    }
  }
}

class _ValueDialog extends StatefulWidget {
  final AttributeValue? initialValue;
  final String displayType;
  final Function(AttributeValue) onSave;

  const _ValueDialog({this.initialValue, required this.displayType, required this.onSave});

  @override
  State<_ValueDialog> createState() => _ValueDialogState();
}

class _ValueDialogState extends State<_ValueDialog> {
  late TextEditingController _valueCtrl;
  late TextEditingController _hexCtrl;

  @override
  void initState() {
    super.initState();
    _valueCtrl = TextEditingController(text: widget.initialValue?.value);
    _hexCtrl = TextEditingController(text: widget.initialValue?.hex);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.initialValue == null ? 'Değer Ekle' : 'Değeri Düzenle'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _valueCtrl,
            decoration: const InputDecoration(labelText: 'Değer (Örn: Kırmızı, XL)'),
          ),
          if (widget.displayType == 'color') ...[
            const SizedBox(height: 12),
            TextField(
              controller: _hexCtrl,
              decoration: const InputDecoration(
                labelText: 'Renk Kodu (Hex)',
                hintText: '#FF0000',
              ),
              onChanged: (v) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Container(
              height: 40,
              width: double.infinity,
              decoration: BoxDecoration(
                color: _tryParseColor(_hexCtrl.text),
                border: Border.all(color: Colors.grey),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
        ElevatedButton(
          onPressed: () {
            if (_valueCtrl.text.isEmpty) return;
            widget.onSave(AttributeValue(
              value: _valueCtrl.text,
              hex: widget.displayType == 'color' ? _hexCtrl.text : null,
            ));
            Navigator.pop(context);
          },
          child: const Text('Kaydet'),
        ),
      ],
    );
  }

  Color? _tryParseColor(String hex) {
    if (hex.isEmpty) return Colors.transparent;
    try {
      return Color(int.parse(hex.replaceAll('#', '0xFF')));
    } catch (_) {
      return Colors.transparent;
    }
  }
}
