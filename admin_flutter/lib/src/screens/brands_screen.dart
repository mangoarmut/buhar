import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/brand.dart';
import '../repositories/brand_repository.dart';
import '../theme/theme_provider.dart';

class BrandsScreen extends StatefulWidget {
  const BrandsScreen({super.key});

  @override
  State<BrandsScreen> createState() => _BrandsScreenState();
}

class _BrandsScreenState extends State<BrandsScreen> {
  final _repository = BrandRepository();
  List<Brand> _brands = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadBrands();
  }

  Future<void> _loadBrands() async {
    setState(() => _isLoading = true);
    try {
      final items = await _repository.getBrands(searchQuery: _searchQuery, pageSize: 100);
      setState(() {
        _brands = items;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    }
  }

  void _showEditDialog([Brand? brand]) {
    showDialog(
      context: context,
      builder: (context) => _BrandDialog(
        brand: brand,
        onSave: () {
          _loadBrands();
          Navigator.pop(context);
        },
      ),
    );
  }

  Future<void> _deleteBrand(Brand brand) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Markayı Sil'),
        content: Text('${brand.name} silinecek. Emin misiniz?'),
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

    if (confirm == true) {
      await _repository.delete(brand.id);
      _loadBrands();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Marka silindi/pasife alındı')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('MARKA YÖNETİMİ',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 0.5)),
                      const Text('Markalar', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showEditDialog(),
                    icon: const Icon(LucideIcons.plus, size: 18),
                    label: const Text('Yeni Marka'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Search
              TextField(
                decoration: InputDecoration(
                  hintText: 'Marka ara...',
                  prefixIcon: Icon(LucideIcons.search, size: 20, color: AppColors.slate400),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.slate200)),
                  enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.slate200)),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                ),
                onChanged: (val) {
                  _searchQuery = val;
                  _loadBrands();
                },
              ),
              const SizedBox(height: 16),

              // Table
              SizedBox(
                height: MediaQuery.of(context).size.height - 250, // Finite height for the inner column's expanded child
                child: _isLoading 
                  ? const Center(child: CircularProgressIndicator())
                  : Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: BorderSide(color: AppColors.slate200),
                      ),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: _brands.length,
                        separatorBuilder: (ctx, index) => const Divider(height: 1),
                        itemBuilder: (context, index) {
                          final brand = _brands[index];
                          return ListTile(
                            leading: Container(
                              width: 40, height: 40,
                              decoration: BoxDecoration(color: AppColors.slate100, borderRadius: BorderRadius.circular(8)),
                              child: brand.logoUrl != null 
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(brand.logoUrl!, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(LucideIcons.tag, size: 20))
                                  )
                                : Icon(LucideIcons.tag, size: 20, color: AppColors.slate400),
                            ),
                            title: Text(brand.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text(brand.slug, style: TextStyle(fontSize: 12, color: AppColors.slate500)),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(LucideIcons.pencil, size: 18, color: Colors.blue),
                                  onPressed: () => _showEditDialog(brand),
                                ),
                                IconButton(
                                  icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.red),
                                  onPressed: () => _deleteBrand(brand),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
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

class _BrandDialog extends StatefulWidget {
  final Brand? brand;
  final VoidCallback onSave;

  const _BrandDialog({this.brand, required this.onSave});

  @override
  State<_BrandDialog> createState() => _BrandDialogState();
}

class _BrandDialogState extends State<_BrandDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _slugCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _seoTitleCtrl = TextEditingController();
  final _seoDescCtrl = TextEditingController();
  final _repo = BrandRepository();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.brand != null) {
      _nameCtrl.text = widget.brand!.name;
      _slugCtrl.text = widget.brand!.slug;
      _descCtrl.text = widget.brand!.description ?? '';
      _seoTitleCtrl.text = widget.brand!.seoTitle ?? '';
      _seoDescCtrl.text = widget.brand!.seoDescription ?? '';
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    
    try {
      final data = {
        'name': _nameCtrl.text,
        'slug': _slugCtrl.text,
        'description': _descCtrl.text,
        'seo_title': _seoTitleCtrl.text.isEmpty ? null : _seoTitleCtrl.text,
        'seo_description': _seoDescCtrl.text.isEmpty ? null : _seoDescCtrl.text,
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (widget.brand == null) {
        await _repo.create(data);
      } else {
        await _repo.update(widget.brand!.id, data);
      }
      widget.onSave();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.brand == null ? 'Yeni Marka' : 'Marka Düzenle'),
      content: SizedBox(
        width: 450,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                 TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Marka Adı'),
                  validator: (v) => v!.isEmpty ? 'Gerekli' : null,
                  onChanged: (val) {
                    if (widget.brand == null) {
                       _slugCtrl.text = val.toLowerCase().replaceAll(' ', '-').replaceAll(RegExp(r'[^a-z0-9-]'), '');
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _slugCtrl,
                  decoration: const InputDecoration(labelText: 'Slug (URL)'),
                  validator: (v) => v!.isEmpty ? 'Gerekli' : null,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(labelText: 'Açıklama (Opsiyonel)'),
                  maxLines: 2,
                ),

                const SizedBox(height: 24),
                // SEO Settings
                const Text('SEO AYARLARI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blue)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue.withOpacity(0.1)),
                  ),
                  child: Column(
                    children: [
                      TextFormField(
                        controller: _seoTitleCtrl,
                        decoration: const InputDecoration(
                          labelText: 'SEO Başlığı (Title)',
                          helperText: 'Boş bırakılırsa otomatik oluşturulur.',
                          isDense: true,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _seoDescCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Meta Açıklama (Description)',
                          isDense: true,
                          filled: true,
                          fillColor: Colors.white,
                        ),
                        maxLines: 2,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
        ElevatedButton(
          onPressed: _isSaving ? null : _save,
          child: _isSaving ? const CircularProgressIndicator(strokeWidth: 2) : const Text('Kaydet'),
        ),
      ],
    );
  }
}
