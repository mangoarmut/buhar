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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  List<Category> _categories = [];
  bool _isLoading = true;
  String _searchQuery = '';
  
  // Side Panel State
  Category? _editingCategory;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoading = true);
    try {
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

  void _openSidePanel([Category? category]) {
    setState(() => _editingCategory = category);
    _scaffoldKey.currentState?.openEndDrawer();
  }

  void _closeSidePanel() {
    _scaffoldKey.currentState?.closeEndDrawer();
    setState(() => _editingCategory = null);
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
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kategori silindi')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 768;
    
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.transparent,
      endDrawerEnableOpenDragGesture: false,
      endDrawer: SizedBox(
        width: isDesktop ? 450 : MediaQuery.of(context).size.width * 0.85,
        child: _CategorySidePanel(
          category: _editingCategory,
          allCategories: _categories,
          onSave: () {
            _loadCategories();
            _closeSidePanel();
          },
          onClose: _closeSidePanel,
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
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
                  onPressed: () => _openSidePanel(),
                  icon: const Icon(LucideIcons.plus, size: 18),
                  label: const Text('Yeni Kategori'),
                  style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                ),
              ],
            ),
          ),
          
          // Search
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
                                icon: Icon(LucideIcons.pencil, size: 18, color: AppColors.primary),
                                onPressed: () => _openSidePanel(cat),
                              ),
                              IconButton(
                                icon: Icon(LucideIcons.trash2, size: 18, color: Colors.red.shade400),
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

// ============================================
// Modern Side Panel Widget
// ============================================
class _CategorySidePanel extends StatefulWidget {
  final Category? category;
  final List<Category> allCategories;
  final VoidCallback onSave;
  final VoidCallback onClose;

  const _CategorySidePanel({
    this.category,
    required this.allCategories,
    required this.onSave,
    required this.onClose,
  });

  @override
  State<_CategorySidePanel> createState() => _CategorySidePanelState();
}

class _CategorySidePanelState extends State<_CategorySidePanel> {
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
  late ImageUploadService _uploadService;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    try {
      final apiUrl = Provider.of<String>(context, listen: false);
      _uploadService = ImageUploadService(apiBaseUrl: apiUrl);
    } catch (_) {}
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
    final isNew = widget.category == null;
    
    return Drawer(
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(topLeft: Radius.circular(16), bottomLeft: Radius.circular(16)),
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.05),
              border: Border(bottom: BorderSide(color: AppColors.slate200)),
            ),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(isNew ? LucideIcons.folderPlus : LucideIcons.folderEdit, color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isNew ? 'Yeni Kategori' : 'Kategori Düzenle', 
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      if (!isNew) Text(widget.category!.name, style: TextStyle(color: AppColors.slate500, fontSize: 13)),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: widget.onClose,
                  icon: const Icon(LucideIcons.x),
                  style: IconButton.styleFrom(backgroundColor: AppColors.slate100),
                ),
              ],
            ),
          ),
          
          // Form Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image & Name Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image Picker
                        InkWell(
                          onTap: _isUploading ? null : _pickAndUploadImage,
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            width: 80, height: 80,
                            decoration: BoxDecoration(
                              color: AppColors.slate100,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: AppColors.slate200, width: 2),
                            ),
                            child: _imageUrl != null 
                                 ? ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(_imageUrl!, fit: BoxFit.cover))
                                 : (_isUploading 
                                     ? const Center(child: CircularProgressIndicator(strokeWidth: 2)) 
                                     : Column(
                                         mainAxisAlignment: MainAxisAlignment.center,
                                         children: [
                                           Icon(LucideIcons.imagePlus, color: AppColors.slate400, size: 24),
                                           const SizedBox(height: 4),
                                           Text('Resim', style: TextStyle(color: AppColors.slate400, fontSize: 10)),
                                         ],
                                       )),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            children: [
                               TextFormField(
                                controller: _nameCtrl,
                                decoration: InputDecoration(
                                  labelText: 'Kategori Adı',
                                  hintText: 'Örn: Likitler',
                                  prefixIcon: Icon(LucideIcons.tag, size: 18, color: AppColors.slate400),
                                ),
                                validator: (v) => v!.isEmpty ? 'Gerekli' : null,
                                onChanged: (val) {
                                  if (widget.category == null) {
                                     _slugCtrl.text = val.toLowerCase().replaceAll(' ', '-').replaceAll(RegExp(r'[^a-z0-9-]'), '');
                                  }
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _slugCtrl,
                                decoration: InputDecoration(
                                  labelText: 'Slug (URL)',
                                  hintText: 'likitler',
                                  prefixIcon: Icon(LucideIcons.link, size: 18, color: AppColors.slate400),
                                ),
                                validator: (v) => v!.isEmpty ? 'Gerekli' : null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    
                    // Description
                    TextFormField(
                      controller: _descCtrl,
                      decoration: InputDecoration(
                        labelText: 'Açıklama (Opsiyonel)',
                        prefixIcon: Icon(LucideIcons.fileText, size: 18, color: AppColors.slate400),
                        alignLabelWithHint: true,
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 20),
                    
                    // Parent Category
                    DropdownButtonFormField<String>(
                      value: _parentId,
                      decoration: InputDecoration(
                        labelText: 'Üst Kategori',
                        prefixIcon: Icon(LucideIcons.folderTree, size: 18, color: AppColors.slate400),
                      ),
                      items: [
                        const DropdownMenuItem(value: null, child: Text('Yok (Ana Kategori)')),
                        ...widget.allCategories
                           .where((c) => c.id != widget.category?.id)
                           .map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))),
                      ],
                      onChanged: (v) => setState(() => _parentId = v),
                    ),

                    const SizedBox(height: 28),
                    
                    // SEO Section
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.info.withOpacity(0.05),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.info.withOpacity(0.2)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(LucideIcons.search, size: 16, color: AppColors.info),
                              const SizedBox(width: 8),
                              Text('SEO Ayarları', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.info)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _seoTitleCtrl,
                            decoration: const InputDecoration(
                              labelText: 'SEO Başlığı',
                              helperText: 'Boş bırakılırsa otomatik oluşturulur',
                              filled: true,
                              fillColor: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _seoDescCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Meta Açıklama',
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
          
          // Footer Actions
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: AppColors.slate200)),
              boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -2))],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: widget.onClose,
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
                    child: const Text('İptal'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: ElevatedButton.icon(
                    onPressed: _isSaving ? null : _save,
                    icon: _isSaving ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(LucideIcons.check, size: 18),
                    label: Text(_isSaving ? 'Kaydediliyor...' : 'Kaydet'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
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
