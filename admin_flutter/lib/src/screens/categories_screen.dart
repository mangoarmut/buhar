import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../services/image_upload_service.dart';
import '../models/category.dart';
import '../repositories/category_repository.dart';
import '../widgets/admin_layout.dart';
import '../theme/theme_provider.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _repository = CategoryRepository();
  List<Category> _categories = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoading = true);
    try {
      // Fetch all for admin (ignoring pagination for now as categories are usually < 100)
      final items = await _repository.getCategories(searchQuery: _searchQuery, pageSize: 100);
      setState(() {
        _categories = items;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    }
  }

  void _showEditDialog([Category? category]) {
    showDialog(
      context: context,
      builder: (context) => _CategoryDialog(
        category: category,
        allCategories: _categories,
        onSave: () {
          _loadCategories();
          Navigator.pop(context);
        },
      ),
    );
  }

  Future<void> _deleteCategory(Category category) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kategoriyi Sil'),
        content: Text('${category.name} silinecek. Emin misiniz?'),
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
      await _repository.delete(category.id);
      _loadCategories();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kategori silindi/pasife alındı')));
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
        // Header
        Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('KATEGORİ YÖNETİMİ',
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 0.5)),
                      const Text('Kategoriler', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  ElevatedButton.icon(
                    onPressed: () => _showEditDialog(),
                    icon: const Icon(LucideIcons.plus, size: 18),
                    label: const Text('Yeni Kategori'),
                    style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                  ),
                ],
              ),
            ],
          ),
        ),
        
        // Search & Filter
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: TextField(
            decoration: InputDecoration(
              hintText: 'Kategori ara...',
              prefixIcon: Icon(LucideIcons.search, size: 20, color: AppColors.slate400),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.slate200)),
              enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.slate200)),
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
            ),
            onChanged: (val) {
              _searchQuery = val;
              _loadCategories();
            },
          ),
        ),
        const SizedBox(height: 16),

        // Table List
        Expanded(
          child: _isLoading 
            ? const Center(child: CircularProgressIndicator())
            : Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Card(
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: BorderSide(color: AppColors.slate200),
                  ),
                  child: ListView.separated(
                    itemCount: _categories.length,
                    separatorBuilder: (ctx, index) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      return ListTile(
                        leading: Container(
                          width: 40, height: 40,
                          decoration: BoxDecoration(color: AppColors.slate100, borderRadius: BorderRadius.circular(8)),
                          child: cat.imageUrl != null 
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(cat.imageUrl!, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(LucideIcons.image, size: 20))
                              )
                            : Icon(LucideIcons.layers, size: 20, color: AppColors.slate400),
                        ),
                        title: Text(cat.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(cat.slug, style: TextStyle(fontSize: 12, color: AppColors.slate500)),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(LucideIcons.pencil, size: 18, color: Colors.blue),
                              onPressed: () => _showEditDialog(cat),
                            ),
                            IconButton(
                              icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.red),
                              onPressed: () => _deleteCategory(cat),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
        ),
      ],
      ),
    );
  }
}

class _CategoryDialog extends StatefulWidget {
  final Category? category;
  final List<Category> allCategories;
  final VoidCallback onSave;

  const _CategoryDialog({this.category, required this.allCategories, required this.onSave});

  @override
  State<_CategoryDialog> createState() => _CategoryDialogState();
}

class _CategoryDialogState extends State<_CategoryDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _slugCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _seoTitleCtrl = TextEditingController();
  final _seoDescCtrl = TextEditingController();

  final _repo = CategoryRepository();
  
  String? _parentId;
  String? _imageUrl;
  bool _isSaving = false;
  bool _isUploading = false;
  // Initialize Image Service
  // Note: We need Provider/Context for api url, but let's assume standard behavior or pass it.
  // Ideally ImageUploadService should be provided or instantiated with base URL.
  // We'll use a local helper or mixin if possible, but for now let's use the one from ProductDetail logic pattern.
  // Actually, let's grab it from Provider like ProductDetailScreen.
  late ImageUploadService _uploadService;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    try {
      final apiUrl = Provider.of<String>(context, listen: false);
      _uploadService = ImageUploadService(apiBaseUrl: apiUrl);
    } catch (_) {
       // Fallback or handle error if provider missing
    }
  }

  @override
  void initState() {
    super.initState();
    if (widget.category != null) {
      _nameCtrl.text = widget.category!.name;
      _slugCtrl.text = widget.category!.slug;
      _descCtrl.text = widget.category!.description ?? '';
      _seoTitleCtrl.text = widget.category!.seoTitle ?? '';
      _seoDescCtrl.text = widget.category!.seoDescription ?? '';
      _imageUrl = widget.category!.imageUrl;
      _parentId = widget.category!.parentId;
    }
  }

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() => _isUploading = true);
      try {
         final bytes = await pickedFile.readAsBytes();
         final url = await _uploadService.uploadImage(bytes, pickedFile.name, contentType: pickedFile.mimeType ?? 'image/jpeg');
         setState(() => _imageUrl = url);
      } catch (e) {
         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      } finally {
         setState(() => _isUploading = false);
      }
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
        'image_url': _imageUrl,
        'parent_id': _parentId,
        'seo_title': _seoTitleCtrl.text.isEmpty ? null : _seoTitleCtrl.text,
        'seo_description': _seoDescCtrl.text.isEmpty ? null : _seoDescCtrl.text,
        'updated_at': DateTime.now().toIso8601String(),
      };

      if (widget.category == null) {
        await _repo.create(data);
      } else {
        await _repo.update(widget.category!.id, data);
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
      title: Text(widget.category == null ? 'Yeni Kategori' : 'Kategori Düzenle'),
      content: SizedBox(
        width: 500,
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. General Info
                const Text('GENEL', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image Picker
                    InkWell(
                      onTap: _isUploading ? null : _pickAndUploadImage,
                      child: Container(
                        width: 80, height: 80,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: _imageUrl != null 
                             ? ClipRRect(borderRadius: BorderRadius.circular(8), child: Image.network(_imageUrl!, fit: BoxFit.cover))
                             : (_isUploading ? const Center(child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(LucideIcons.imagePlus, color: Colors.grey)),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        children: [
                           TextFormField(
                            controller: _nameCtrl,
                            decoration: const InputDecoration(labelText: 'Kategori Adı', isDense: true),
                            validator: (v) => v!.isEmpty ? 'Gerekli' : null,
                            onChanged: (val) {
                              if (widget.category == null) {
                                 _slugCtrl.text = val.toLowerCase().replaceAll(' ', '-').replaceAll(RegExp(r'[^a-z0-9-]'), '');
                              }
                            },
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _slugCtrl,
                            decoration: const InputDecoration(labelText: 'Slug', isDense: true),
                            validator: (v) => v!.isEmpty ? 'Gerekli' : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _descCtrl,
                  decoration: const InputDecoration(labelText: 'Açıklama (Opsiyonel)'),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                
                // Parent Category Selection
                DropdownButtonFormField<String>(
                  value: _parentId,
                  decoration: const InputDecoration(labelText: 'Üst Kategori (Opsiyonel)', isDense: true, border: OutlineInputBorder()),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('Yok (Ana Kategori)')),
                    ...widget.allCategories
                       .where((c) => c.id != widget.category?.id) // Prevent self-parenting
                       .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
                  ],
                  onChanged: (v) => setState(() => _parentId = v),
                ),

                const SizedBox(height: 24),
                // 2. SEO Settings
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
