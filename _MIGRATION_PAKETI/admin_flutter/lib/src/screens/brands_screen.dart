import '../widgets/admin_list_tile.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../services/image_upload_service.dart';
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
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  
  List<Brand> _brands = [];
  bool _isLoading = true;
  String _searchQuery = '';
  
  // Side Panel State
  Brand? _editingBrand;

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

  void _openSidePanel([Brand? brand]) {
    setState(() => _editingBrand = brand);
    _scaffoldKey.currentState?.openEndDrawer();
  }

  void _closeSidePanel() {
    _scaffoldKey.currentState?.closeEndDrawer();
    setState(() => _editingBrand = null);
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
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Marka silindi')));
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
        child: _BrandSidePanel(
          brand: _editingBrand,
          onSave: () {
            _loadBrands();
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
                    Text('MARKA YÖNETİMİ',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 0.5)),
                    const Text('Markalar', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _openSidePanel(),
                  icon: const Icon(LucideIcons.plus, size: 18),
                  label: const Text('Yeni Marka'),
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
                hintText: 'Marka ara...',
                prefixIcon: Icon(LucideIcons.search, size: 20, color: AppColors.slate400),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.slate200)),
                enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: AppColors.slate200)),
                contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
              ),
              onChanged: (val) {
                _searchQuery = val;
                _loadBrands();
              },
            ),
          ),
          const SizedBox(height: 16),

          // Content
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : _brands.isEmpty 
                  ? const Center(child: Text('Henüz marka eklenmemiş'))
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                      itemCount: _brands.length,
                      itemBuilder: (context, index) {
                        final brand = _brands[index];
                        return AdminListTile(
                          // On mobile/desktop, tap opens edit
                          onTap: () => _openSidePanel(brand),
                          
                          leading: Container(
                            width: 48, height: 48,
                            decoration: BoxDecoration(color: AppColors.slate100, borderRadius: BorderRadius.circular(8)),
                            child: brand.logoUrl != null 
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(brand.logoUrl!, fit: BoxFit.cover, errorBuilder: (_,__,___) => const Icon(LucideIcons.tag, size: 20))
                                )
                              : const Icon(LucideIcons.tag, size: 20, color: AppColors.slate400),
                          ),
                          
                          title: Text(brand.name),
                          subtitle: Text(brand.slug, style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
                          
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(LucideIcons.pencil, size: 18, color: AppColors.primary),
                                onPressed: () => _openSidePanel(brand),
                                tooltip: 'Düzenle',
                              ),
                              IconButton(
                                icon: Icon(LucideIcons.trash2, size: 18, color: Colors.red.shade400),
                                onPressed: () => _deleteBrand(brand),
                                tooltip: 'Sil',
                              ),
                            ],
                          ),
                        );
                      },
                    ),
          ),
          
          if (_brands.isNotEmpty) const SizedBox(height: 16),

        ],
      ),
    );
  }
}

// ============================================
// Modern Side Panel Widget
// ============================================
class _BrandSidePanel extends StatefulWidget {
  final Brand? brand;
  final VoidCallback onSave;
  final VoidCallback onClose;

  const _BrandSidePanel({
    this.brand,
    required this.onSave,
    required this.onClose,
  });

  @override
  State<_BrandSidePanel> createState() => _BrandSidePanelState();
}

class _BrandSidePanelState extends State<_BrandSidePanel> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _slugCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _seoTitleCtrl = TextEditingController();
  final _seoDescCtrl = TextEditingController();

  final _repo = BrandRepository();
  
  String? _logoUrl;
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
    if (widget.brand != null) {
      _nameCtrl.text = widget.brand!.name;
      _slugCtrl.text = widget.brand!.slug;
      _descCtrl.text = widget.brand!.description ?? '';
      _seoTitleCtrl.text = widget.brand!.seoTitle ?? '';
      _seoDescCtrl.text = widget.brand!.seoDescription ?? '';
      _logoUrl = widget.brand!.logoUrl;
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
         setState(() => _logoUrl = url);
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
        'logo_url': _logoUrl,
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
    final isNew = widget.brand == null;
    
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
                  child: Icon(isNew ? LucideIcons.plusCircle : LucideIcons.tag, color: AppColors.primary, size: 22),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(isNew ? 'Yeni Marka' : 'Marka Düzenle', 
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      if (!isNew) Text(widget.brand!.name, style: TextStyle(color: AppColors.slate500, fontSize: 13)),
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
                    // Logo & Name Row
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Logo Picker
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
                            child: _logoUrl != null 
                                 ? ClipRRect(borderRadius: BorderRadius.circular(10), child: Image.network(_logoUrl!, fit: BoxFit.cover))
                                 : (_isUploading 
                                     ? const Center(child: CircularProgressIndicator(strokeWidth: 2)) 
                                     : Column(
                                         mainAxisAlignment: MainAxisAlignment.center,
                                         children: [
                                           Icon(LucideIcons.imagePlus, color: AppColors.slate400, size: 24),
                                           const SizedBox(height: 4),
                                           Text('Logo', style: TextStyle(color: AppColors.slate400, fontSize: 10)),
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
                                  labelText: 'Marka Adı',
                                  hintText: 'Örn: Apple',
                                  prefixIcon: Icon(LucideIcons.tag, size: 18, color: AppColors.slate400),
                                ),
                                validator: (v) => v!.isEmpty ? 'Gerekli' : null,
                                onChanged: (val) {
                                  if (widget.brand == null) {
                                     _slugCtrl.text = val.toLowerCase().replaceAll(' ', '-').replaceAll(RegExp(r'[^a-z0-9-]'), '');
                                  }
                                },
                              ),
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _slugCtrl,
                                decoration: InputDecoration(
                                  labelText: 'Slug (URL)',
                                  hintText: 'apple',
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
