import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:image_picker/image_picker.dart';
import '../repositories/repositories.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/image_upload_service.dart';
import '../theme/theme_provider.dart';
import '../widgets/admin_layout.dart';
import 'dashboard_screen.dart';
import '../widgets/widgets.dart';
import '../providers/user_provider.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product? product;

  final VoidCallback onBack;

  const ProductDetailScreen({super.key, this.product, required this.onBack});

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productRepo = ProductRepository();
  final _brandRepo = BrandRepository();
  final _categoryRepo = CategoryRepository();
  final _attributeRepo = AttributeRepository();
  late ImageUploadService _uploadService;

  late TextEditingController _nameController;
  late TextEditingController _slugController;
  late TextEditingController _skuController;
  late TextEditingController _descriptionController;
  late TextEditingController _priceController;
  late TextEditingController _comparePriceController;
  late TextEditingController _stockController;
  late TextEditingController _seoTitleController;
  late TextEditingController _seoDescController;
  
  String _selectedProductType = 'standard'; // 'standard', 'salt', 'disposable'
  String? _selectedBrandId;
  String? _selectedCategoryId; // Legacy (only for init check if needed)
  List<String> _selectedCategoryIds = []; // Multi-Select Support
  String? _imageUrl;
  bool _isActive = true;
  bool _isFeatured = false;
  bool _isNew = false;
  bool _isBestSeller = false;
  
  List<Brand> _brands = [];
  List<Category> _categories = [];
  List<String> _galleryUrls = [];
  List<ProductVariant> _variants = [];
  
  // Attributes
  List<ProductAttribute> _availableAttributes = [];
  Map<String, Set<String>> _selectedAttributeValues = {}; // STATIC SPECS (Info Only)

  
  bool _isLoadingData = true;
  bool _isSaving = false;
  bool _isUploading = false;
  bool _isUploadingGallery = false;
  
  // Bulk variant price update
  final _bulkVariantPriceController = TextEditingController();
  
  // NEW: Inline variant form (popup-free)
  bool _showInlineVariantForm = false;
  final _inlineVariantNameController = TextEditingController();
  final _inlineVariantSkuController = TextEditingController();
  final _inlineVariantPriceController = TextEditingController();
  final _inlineVariantStockController = TextEditingController(text: '0');
  final _inlineVariantColorController = TextEditingController(); // NEW: Color hex

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final apiUrl = Provider.of<String>(context, listen: false);
    _uploadService = ImageUploadService(apiBaseUrl: apiUrl);
  }

  @override
  void initState() {
    super.initState();
    _initializeControllers();
    _loadData();
  }

  void _initializeControllers() {
    final p = widget.product;
    _nameController = TextEditingController(text: p?.name);
    _slugController = TextEditingController(text: p?.slug);
    _skuController = TextEditingController(text: p?.sku);
    _descriptionController = TextEditingController(text: p?.description);
    _priceController = TextEditingController(text: p?.price.toString());
    _comparePriceController = TextEditingController(text: p?.comparePrice?.toString());
    _stockController = TextEditingController(text: p?.stockQuantity.toString() ?? '0');
    _seoTitleController = TextEditingController(text: p?.seoTitle ?? '');
    _seoDescController = TextEditingController(text: p?.seoDescription ?? '');
    
    _selectedBrandId = p?.brandId;
    _selectedCategoryId = p?.categoryId;
    _selectedCategoryIds = List.from(p?.categoryIds ?? []);
    
    // Fallback: If categoryIds empty but categoryId exists (legacy data), add it
    if (_selectedCategoryIds.isEmpty && p?.categoryId != null) {
      _selectedCategoryIds.add(p!.categoryId!);
    }
    _imageUrl = p?.imageUrl;
    _galleryUrls = List.from(p?.galleryUrls ?? []);
    _variants = List.from(p?.variants ?? []);
    _isActive = p?.isActive ?? true;
    _isFeatured = p?.isFeatured ?? false;
    _isNew = p?.isNew ?? false;
    _isBestSeller = p?.isBestSeller ?? false;
    _selectedProductType = p?.productType ?? 'standard';

    // Auto-generate slug and SKU listener
    // Auto-generate slug and SKU listener
    _nameController.addListener(() {
      if (widget.product == null) { // Only auto-generate for new products
        final raw = _nameController.text;
        final slug = _slugify(raw);
        _slugController.text = slug;
        _skuController.text = slug.toUpperCase().replaceAll('-', '_');
      }
    });
  }

  String _slugify(String text) {
    var str = text.toLowerCase();
    
    // Turkish character map
    final map = {
      'ç': 'c', 'ğ': 'g', 'ı': 'i', 'ö': 'o', 'ş': 's', 'ü': 'u',
      'Ç': 'c', 'Ğ': 'g', 'İ': 'i', 'Ö': 'o', 'Ş': 's', 'Ü': 'u',
    };
    
    map.forEach((key, value) {
      str = str.replaceAll(key, value);
    });

    return str
        .replaceAll(RegExp(r'[^a-z0-9\s-]'), '') // Remove special chars
        .replaceAll(RegExp(r'\s+'), '-') // Space to dash
        .trim();
  }


  Future<void> _loadData() async {
    try {
      final brands = await _brandRepo.getBrands();
      final categories = await _categoryRepo.getCategories();
      
      if (mounted) {
        setState(() {
          _brands = brands;
          _categories = categories;
        });
        
        // 🔧 FIX: Reload product with full data (categories, variants) via getById
        if (widget.product != null) {
          final fullProduct = await _productRepo.getById(widget.product!.id);
          if (fullProduct != null && mounted) {
            setState(() {
              _selectedCategoryIds = List.from(fullProduct.categoryIds);
              _variants = List.from(fullProduct.variants ?? []);
              // Fallback if still empty
              if (_selectedCategoryIds.isEmpty && fullProduct.categoryId != null) {
                _selectedCategoryIds.add(fullProduct.categoryId!);
              }
              // 🔧 FIX: Auto-sync stock from variants total
              if (_variants.isNotEmpty) {
                _stockController.text = _calculateTotalStock().toString();
              }
            });
          }
        }
        
        // Load Attributes
        final attrs = await _attributeRepo.getAttributes();
        _availableAttributes = attrs;

        // Load Selected Values if Product exists
        final p = widget.product;
        if (p != null) {
           final values = await _attributeRepo.getProductAttributeValues(p.id);
           // Link back to attributes
           for (var valId in values) {
             for (var attr in attrs) {
               if (attr.values.any((v) => v.id == valId)) {
                 _selectedAttributeValues.putIfAbsent(attr.id, () => {}).add(valId);
                 break;
               }
             }
           }
        }
        
        if (mounted) setState(() => _isLoadingData = false);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Veri yüklenemedi: $e'), backgroundColor: Colors.red),
        );
        setState(() => _isLoadingData = false);
      }
    }
  }

  /// Apply bulk price update to all variants
  Future<void> _applyBulkVariantPriceUpdate() async {
    final input = _bulkVariantPriceController.text.trim();
    if (input.isEmpty) return;
    
    final parentPrice = double.tryParse(_priceController.text) ?? 0.0;
    
    try {
      setState(() => _isSaving = true);
      
      for (final variant in _variants) {
        double newPrice = variant.price ?? parentPrice;
        
        if (input.startsWith('%')) {
          final percent = double.tryParse(input.substring(1)) ?? 0.0;
          newPrice = newPrice * (1 + percent / 100);
        } else if (input.startsWith('+')) {
          final amount = double.tryParse(input.substring(1)) ?? 0.0;
          newPrice = newPrice + amount;
        } else if (input.startsWith('-')) {
          final amount = double.tryParse(input.substring(1)) ?? 0.0;
          newPrice = newPrice - amount;
        } else {
          newPrice = double.tryParse(input) ?? newPrice;
        }
        
        if (newPrice < 0) newPrice = 0;
        
        await _productRepo.updateVariant(variant.id, {'price': newPrice});
      }
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${_variants.length} varyant güncellendi'), backgroundColor: Colors.green),
      );
      
      _bulkVariantPriceController.clear();
      await _refreshProduct();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    try {
      final data = {
        'name': _nameController.text,
        'slug': _slugController.text,
        'sku': _skuController.text,
        'description': _descriptionController.text,
        'price': double.tryParse(_priceController.text) ?? 0.0,
        'compare_price': double.tryParse(_comparePriceController.text),
        'stock_quantity': int.tryParse(_stockController.text) ?? 0,
        'brand_id': _selectedBrandId,
        'category_id': _selectedCategoryIds.isNotEmpty ? _selectedCategoryIds.first : null, // Legacy Fallback
        'category_ids': _selectedCategoryIds.toList(), // New Multi-Category payload (List)
        'image_url': _imageUrl,
        'gallery_urls': _galleryUrls,
        'is_active': _isActive,
        'is_bestseller': _isBestSeller,
        'seo_title': _seoTitleController.text.isEmpty ? null : _seoTitleController.text,
        'seo_description': _seoDescController.text.isEmpty ? null : _seoDescController.text,
        'product_type': _selectedProductType,
        'store_id': Provider.of<UserProvider>(context, listen: false).currentStoreId,
      };

      // Auto update stock status
      final stock = data['stock_quantity'] as int;
      data['stock_status'] = stock <= 0 ? 'out_of_stock' : stock <= 10 ? 'low_stock' : 'in_stock';

      if (widget.product == null) {
      final newProduct = await _productRepo.create(data);
      // Save Attributes
      // Save Attributes (Flatten Set to List)
      final allSelectedValues = _selectedAttributeValues.values.expand((set) => set).toList();
      await _attributeRepo.saveProductAttributes(newProduct.id, allSelectedValues);
    } else {
      await _productRepo.update(widget.product!.id, data);
      // Save Attributes (Flatten Set to List)
      final allSelectedValues = _selectedAttributeValues.values.expand((set) => set).toList();
      await _attributeRepo.saveProductAttributes(widget.product!.id, allSelectedValues);
    }  

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ürün başarıyla kaydedildi'), backgroundColor: Colors.green),
        );
        widget.onBack();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _pickAndUploadImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() => _isUploading = true);
      try {
        final bytes = await pickedFile.readAsBytes();
        final url = await _uploadService.uploadImage(
          bytes, 
          pickedFile.name, 
          contentType: pickedFile.mimeType ?? 'image/jpeg',
        );
        if (url != null) {
          setState(() => _imageUrl = url);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text('Resim başarıyla yüklendi ✅'), backgroundColor: Colors.green, duration: Duration(seconds: 2)),
            );
          }
        } else {
          throw Exception('Upload failed');
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Resim yüklenemedi'), backgroundColor: Colors.red),
          );
        }
      } finally {
        setState(() => _isUploading = false);
      }
    }
  }

  Future<void> _pickAndUploadGalleryImage() async {
    final picker = ImagePicker();
    final List<XFile> pickedFiles = await picker.pickMultiImage();

    if (pickedFiles.isNotEmpty) {
      setState(() => _isUploadingGallery = true);
      try {
        for (final file in pickedFiles) {
          final bytes = await file.readAsBytes();
          final url = await _uploadService.uploadImage(
            bytes, 
            file.name,
            contentType: file.mimeType ?? 'image/jpeg',
          );
          if (url != null) {
            setState(() => _galleryUrls.add(url));
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Galeri yüklemesi başarısız'), backgroundColor: Colors.red),
          );
        }
      } finally {
        setState(() => _isUploadingGallery = false);
      }
    }
  }

  Future<void> _showCategorySelectionDialog() async {
    await showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            // Organize Categories into Hierarchy inside builder to support live updates
            final roots = _categories.where((c) => c.parentId == null).toList();
            final childrenMap = <String, List<Category>>{};
            for (var c in _categories) {
              if (c.parentId != null) {
                childrenMap.putIfAbsent(c.parentId!, () => []).add(c);
              }
            }

            final List<Category> displayList = [];
            final List<int> indentLevel = [];

            void buildList(String? parentId, int level) {
              final relevant = parentId == null ? roots : (childrenMap[parentId] ?? []);
              for (var cat in relevant) {
                displayList.add(cat);
                indentLevel.add(level);
                buildList(cat.id, level + 1);
              }
            }
            buildList(null, 0);

            return AlertDialog(
              title: Row(
                children: [
                   const Expanded(child: Text('Kategorileri Seç')),
                   TextButton.icon(
                     icon: const Icon(LucideIcons.plus, size: 16),
                     label: const Text('Hızlı Ekle'),
                     onPressed: () async {
                        // Quick Add Logic
                        String? newName;
                        await showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text('Yeni Kategori'),
                            content: TextField(
                              autofocus: true,
                              decoration: const InputDecoration(labelText: 'Kategori Adı', hintText: 'Örn: Yeni Model'),
                              onChanged: (v) => newName = v,
                            ),
                            actions: [
                              TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
                              ElevatedButton(
                                onPressed: () => Navigator.pop(ctx, newName),
                                child: const Text('Ekle'),
                              )
                            ],
                          )
                        ).then((val) async {
                          if (val != null && val.toString().isNotEmpty) {
                            try {
                              // Simple slugify
                              final slug = val.toString().toLowerCase().replaceAll(' ', '-').replaceAll(RegExp(r'[^a-z0-9-]'), '');
                              final newCat = await _categoryRepo.create({
                                'name': val,
                                'slug': slug,
                                'is_active': true,
                                'parent_id': null // Default to root for quick add
                              });
                              
                              if (mounted) {
                                setStateDialog(() {
                                  _categories.add(newCat);
                                  _selectedCategoryIds.add(newCat.id);
                                });
                                // Force main screen update too
                                setState(() {});
                              }
                            } catch (e) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
                            }
                          }
                        });
                     },
                   )
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                height: 400,
                child: displayList.isEmpty 
                  ? const Center(child: Text('Liste boş')) 
                  : ListView.separated(
                  itemCount: displayList.length,
                  separatorBuilder: (ctx, i) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final cat = displayList[index];
                    final level = indentLevel[index];
                    final isSelected = _selectedCategoryIds.contains(cat.id);
                    
                    return InkWell(
                      onTap: () {
                         setStateDialog(() {
                            if (isSelected) {
                              _selectedCategoryIds.remove(cat.id);
                            } else {
                              _selectedCategoryIds.add(cat.id);
                            }
                         });
                      },
                      child: Padding(
                        padding: EdgeInsets.only(left: 16.0 + (level * 24), top: 12, bottom: 12, right: 16),
                        child: Row(
                          children: [
                            Icon(
                              isSelected ? LucideIcons.checkSquare : LucideIcons.square,
                              color: isSelected ? AppColors.primary : Colors.grey,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(child: Text(cat.name, style: TextStyle(fontWeight: level == 0 ? FontWeight.bold : FontWeight.normal))),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context), 
                  child: const Text('Tamam, Kapat')
                ),
              ],
            );
          }
        );
      },
    );
    if (mounted) setState(() {}); 
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingData) {
      return const Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final isDesktop = MediaQuery.of(context).size.width >= 1000;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Row(
                children: [
                  IconButton(
                    onPressed: widget.onBack,
                    icon: const Icon(LucideIcons.arrowLeft, size: 20),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                        side: const BorderSide(color: AppColors.slate200),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.product == null ? 'YENİ ÜRÜN' : 'ÜRÜN DÜZENLE',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                          letterSpacing: 1.0,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _nameController.text.isEmpty ? 'Yeni Ürün Ekle' : _nameController.text,
                        style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const Spacer(),
                  ElevatedButton.icon(
                    onPressed: _isSaving ? null : _saveProduct,
                    icon: _isSaving
                        ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(LucideIcons.save, size: 18),
                    label: Text(_isSaving ? 'Kaydediliyor...' : 'Kaydet'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      elevation: 0,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Side-by-side or stacked layout
              if (isDesktop)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 2, child: _buildGeneralSection()),
                    const SizedBox(width: 24),
                    Expanded(flex: 1, child: _buildSideSection()),
                  ],
                )
              else
                Column(
                  children: [
                    _buildGeneralSection(),
                    const SizedBox(height: 24),
                    _buildSideSection(),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildGeneralSection() {
    return Column(
      children: [
        _buildSectionCard(
          title: 'Genel Bilgiler',
          children: [
            _buildTextField(
              controller: _nameController,
              label: 'Ürün Adı',
              required: true,
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _slugController,
              label: 'Slug (URL)',
              helperText: 'Otomatik oluşturulur',
            ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _descriptionController,
              label: 'Açıklama',
              maxLines: 6,
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _skuController,
                    label: 'SKU (Stok Kodu)',
                    helperText: 'Benzersiz ürün kodu',
                  ),
                ),
                const SizedBox(width: 8),
                Padding(
                  padding: const EdgeInsets.only(bottom: 24.0), // Align with input
                  child: IconButton(
                    onPressed: () {
                      if (_nameController.text.isNotEmpty) {
                         final slug = _slugify(_nameController.text);
                         setState(() {
                           _skuController.text = slug.toUpperCase().replaceAll('-', '_');
                         });
                         ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('SKU Oluşturuldu')));
                      }
                    },
                    icon: const Icon(LucideIcons.refreshCw, size: 18),
                    tooltip: 'Otomatik Oluştur',
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.grey.shade100,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: AppColors.lightBorder)),
                    ),
                  ),
                )
              ],
            ),
            const SizedBox(height: 16),
            // _buildProductTypeSelector removed
          ],
        ),
        const SizedBox(height: 24),
        _buildSectionCard(
          title: 'Görseller (${1 + _galleryUrls.length})',
          children: [
            // Info banner
            Container(
              padding: const EdgeInsets.all(10),
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(LucideIcons.info, size: 16, color: Theme.of(context).primaryColor),
                  const SizedBox(width: 8),
                  Expanded(child: Text('İlk görsel ana görsel olarak kullanılır. Sıralamak için sürükle-bırak yapın.',
                    style: TextStyle(fontSize: 12, color: Theme.of(context).primaryColor))),
                ],
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Main Image (Left Side)
                Column(
                  children: [
                    const Text('Ana Görsel', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    const SizedBox(height: 8),
                    GestureDetector(
                      onTap: _isUploading ? null : _pickAndUploadImage,
                      child: Container(
                        width: 160,
                        height: 160,
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.primary, width: 2),
                        ),
                        child: _imageUrl != null
                            ? Stack(
                                fit: StackFit.expand,
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: NetworkImageWrapper(imageUrl: _imageUrl, fit: BoxFit.cover, borderRadius: 8),
                                  ),
                                  Positioned(
                                    top: 4,
                                    right: 4,
                                    child: InkWell(
                                      onTap: () => setState(() => _imageUrl = null),
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                        child: const Icon(LucideIcons.trash2, size: 14, color: Colors.red),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 4,
                                    left: 4,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Text('ANA', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  _isUploading
                                      ? const CircularProgressIndicator()
                                      : Icon(LucideIcons.imagePlus, size: 36, color: AppColors.primary),
                                  const SizedBox(height: 8),
                                  const Text('Tıkla & Yükle', style: TextStyle(color: Colors.grey, fontSize: 11)),
                                ],
                              ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                // Gallery (Right Side) - Drag-Drop Grid
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Galeri', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          OutlinedButton.icon(
                            onPressed: _isUploadingGallery ? null : _pickAndUploadGalleryImage,
                            icon: _isUploadingGallery 
                                ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2))
                                : const Icon(LucideIcons.plus, size: 14),
                            label: Text(_isUploadingGallery ? 'Yükleniyor' : 'Ekle', style: const TextStyle(fontSize: 12)),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              visualDensity: VisualDensity.compact,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (_galleryUrls.isEmpty)
                        Container(
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: AppColors.lightBorder),
                          ),
                          child: const Center(
                            child: Text('Galeri boş. "Ekle" ile görsel yükleyin.', style: TextStyle(color: Colors.grey, fontSize: 11)),
                          ),
                        )
                      else
                        Container(
                          color: Colors.white,
                          child: SizedBox(
                          height: 120,
                          child: Material(
                            color: Colors.white, // White background explicitly
                            child: ReorderableListView.builder(
                            scrollDirection: Axis.horizontal,
                            buildDefaultDragHandles: false,
                            proxyDecorator: (child, index, animation) {
                              return Material(
                                color: Colors.white,
                                elevation: 4,
                                shadowColor: Colors.black26,
                                child: child,
                              );
                            },
                            itemCount: _galleryUrls.length,
                            onReorder: (oldIndex, newIndex) {
                              setState(() {
                                if (newIndex > oldIndex) newIndex--;
                                final item = _galleryUrls.removeAt(oldIndex);
                                _galleryUrls.insert(newIndex, item);
                              });
                            },
                            itemBuilder: (context, index) {
                              return ReorderableDragStartListener(
                                key: ValueKey(_galleryUrls[index]),
                                index: index,
                                child: Container(
                                  width: 100,
                                  height: 100,
                                  margin: const EdgeInsets.only(right: 8),
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(color: AppColors.lightBorder),
                                  ),
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: NetworkImageWrapper(imageUrl: _galleryUrls[index], fit: BoxFit.cover, borderRadius: 8),
                                      ),
                                      Positioned(
                                        top: 2,
                                        right: 2,
                                        child: InkWell(
                                          onTap: () => setState(() => _galleryUrls.removeAt(index)),
                                          child: Container(
                                            padding: const EdgeInsets.all(3),
                                            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                                            child: const Icon(LucideIcons.x, size: 12, color: Colors.red),
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        bottom: 2,
                                        left: 2,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                          decoration: BoxDecoration(
                                            color: Colors.black54,
                                            borderRadius: BorderRadius.circular(3),
                                          ),
                                          child: Text('${index + 1}', style: const TextStyle(color: Colors.white, fontSize: 9)),
                                        ),
                                      ),
                                      const Positioned(
                                        top: 2,
                                        left: 2,
                                        child: Icon(LucideIcons.gripVertical, size: 14, color: Colors.white70),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
                        ))),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 24),
        _buildSectionCard(
          title: 'Fiyatlandırma',
          children: [
            Row(
              children: [
                Expanded(
                  child: _buildTextField(
                    controller: _priceController,
                    label: 'Fiyat (₺)',
                    isNumber: true,
                    required: true,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildTextField(
                    controller: _comparePriceController,
                    label: 'Kş. Fiyat (₺)',
                    isNumber: true,
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 24),
        _buildVariantsSection(), // Variants moved ABOVE Specifications
        
        const SizedBox(height: 24),
        _buildSpecificationsCard(),
      ],
    );
  }



  Widget _buildVariantsSection() {
    // NOTE: No longer blocking new products - generator will auto-save product first

    return Column(
      children: [
        if (_variants.isNotEmpty)
          _buildSectionCard(
            title: 'Varyant Listesi (${_variants.length})',
            children: [
              // Bulk Price Update Row
              Container(
                padding: const EdgeInsets.all(12),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(LucideIcons.calculator, size: 14, color: Colors.blue),
                        const SizedBox(width: 4),
                        const Text('Fiyat:', style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500)),
                      ],
                    ),
                    SizedBox(
                      width: 70,
                      child: TextField(
                        controller: _bulkVariantPriceController,
                        decoration: const InputDecoration(
                          hintText: '+50',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                          border: OutlineInputBorder(),
                        ),
                        style: const TextStyle(fontSize: 11),
                        keyboardType: TextInputType.number,
                      ),
                    ),
                    SizedBox(
                      height: 30,
                      child: ElevatedButton(
                        onPressed: _applyBulkVariantPriceUpdate,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                        ),
                        child: const Text('Uygula', style: TextStyle(fontSize: 10)),
                      ),
                    ),
                    Tooltip(
                      message: 'Örn: +50 (₺ ekle), -20 (₺ çıkar), %10 (yüzde)',
                      child: Icon(LucideIcons.helpCircle, size: 14, color: Colors.grey.shade500),
                    ),
                  ],
                ),
              ),
              // Inline Editable Variant Table
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.lightBorder),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  children: [
                    // Header
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(8),
                          topRight: Radius.circular(8),
                        ),
                      ),
                      child: const Row(
                        children: [
                          SizedBox(width: 32), // Color swatch column
                          Expanded(flex: 2, child: Text('Ad', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                          Expanded(flex: 2, child: Text('SKU', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Fiyat', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                          Expanded(flex: 1, child: Text('Stok', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                          SizedBox(width: 80), // Actions column
                        ],
                      ),
                    ),
                    // Variant Rows
                    ...List.generate(_variants.length, (index) {
                      final variant = _variants[index];
                      final colorHex = variant.options?['colorHex'] as String?;
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: AppColors.lightBorder)),
                        ),
                        child: Row(
                          children: [
                            // Color swatch
                            SizedBox(
                              width: 32,
                              child: colorHex != null && colorHex.isNotEmpty
                                ? Container(
                                    width: 20, height: 20,
                                    decoration: BoxDecoration(
                                      color: Color(int.parse('0xFF${colorHex.replaceAll('#', '')}')),
                                      borderRadius: BorderRadius.circular(4),
                                      border: Border.all(color: AppColors.lightBorder),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                            ),
                            Expanded(flex: 2, child: Text(variant.name, style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13))),
                            Expanded(flex: 2, child: Text(variant.sku, style: TextStyle(fontSize: 11, color: Colors.grey.shade600))),
                            Expanded(
                              flex: 1,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: TextFormField(
                                  key: ValueKey('ev_price_${variant.id}_${variant.price}'),
                                  initialValue: (variant.price ?? 0).toStringAsFixed(0),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                                    border: OutlineInputBorder(),
                                  ),
                                  style: const TextStyle(fontSize: 12),
                                  keyboardType: TextInputType.number,
                                  onFieldSubmitted: (val) async {
                                    await _productRepo.updateVariant(variant.id, {'price': double.tryParse(val) ?? 0});
                                    _refreshProduct();
                                  },
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 1,
                              child: Padding(
                                padding: const EdgeInsets.only(right: 4),
                                child: TextFormField(
                                  key: ValueKey('ev_stock_${variant.id}_${variant.stockQuantity}'),
                                  initialValue: variant.stockQuantity.toString(),
                                  decoration: const InputDecoration(
                                    isDense: true,
                                    contentPadding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                                    border: OutlineInputBorder(),
                                  ),
                                  style: const TextStyle(fontSize: 12),
                                  keyboardType: TextInputType.number,
                                  onFieldSubmitted: (val) async {
                                    final stock = int.tryParse(val) ?? 0;
                                    await _productRepo.updateVariant(variant.id, {
                                      'stock_quantity': stock,
                                      'stock_status': stock > 0 ? 'in_stock' : 'out_of_stock',
                                    });
                                    _refreshProduct();
                                  },
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 80,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  IconButton(
                                    icon: const Icon(LucideIcons.trash2, size: 16, color: Colors.red),
                                    onPressed: () => _deleteVariant(variant.id),
                                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                                    padding: EdgeInsets.zero,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              // INLINE VARIANT FORM (replaces popup)
              if (!_showInlineVariantForm)
                OutlinedButton.icon(
                  onPressed: () => setState(() => _showInlineVariantForm = true),
                  icon: const Icon(LucideIcons.plus, size: 16),
                  label: const Text('Yeni Varyant Ekle'),
                )
              else
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.green.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.green.shade300),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(LucideIcons.plus, size: 16, color: Colors.green),
                          const SizedBox(width: 8),
                          const Text('Yeni Varyant', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
                          const Spacer(),
                          IconButton(
                            icon: const Icon(LucideIcons.x, size: 16),
                            onPressed: () => setState(() {
                              _showInlineVariantForm = false;
                              _inlineVariantNameController.clear();
                              _inlineVariantSkuController.clear();
                              _inlineVariantPriceController.clear();
                              _inlineVariantStockController.text = '0';
                              _inlineVariantColorController.clear(); // Clear color
                            }),
                            tooltip: 'İptal',
                            constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
                            padding: EdgeInsets.zero,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          // Color preview box
                          Container(
                            width: 32, height: 32,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              color: _parseColorHex(_inlineVariantColorController.text),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.grey.shade400),
                            ),
                            child: _inlineVariantColorController.text.isEmpty
                              ? const Icon(LucideIcons.palette, size: 14, color: Colors.grey)
                              : null,
                          ),
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: _inlineVariantNameController,
                              decoration: const InputDecoration(
                                labelText: 'Varyant Adı',
                                hintText: 'Örn: Kırmızı - XL',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                              style: const TextStyle(fontSize: 13),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SizedBox(
                            width: 90,
                            child: TextField(
                              controller: _inlineVariantColorController,
                              decoration: const InputDecoration(
                                labelText: 'Renk',
                                hintText: '#FF0000',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                              style: const TextStyle(fontSize: 12),
                              onChanged: (_) => setState(() {}), // Refresh preview
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _inlineVariantPriceController,
                              decoration: const InputDecoration(
                                labelText: 'Fiyat (₺)',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                              style: const TextStyle(fontSize: 13),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _inlineVariantStockController,
                              decoration: const InputDecoration(
                                labelText: 'Stok',
                                isDense: true,
                                border: OutlineInputBorder(),
                              ),
                              style: const TextStyle(fontSize: 13),
                              keyboardType: TextInputType.number,
                            ),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: _addInlineVariant,
                            icon: const Icon(LucideIcons.check, size: 14),
                            label: const Text('Ekle'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        
        const SizedBox(height: 24),
        
        // Shopify Style Generator
        ProductVariationGenerator(
          parentSku: _skuController.text.isNotEmpty ? _skuController.text : null,
          parentPrice: double.tryParse(_priceController.text),
          onGenerate: (variants) async {
             setState(() => _isSaving = true);
             int count = 0;
             String? productId;
             
             try {
               // AUTO-SAVE: If product is new, save it first
               if (widget.product == null) {
                 if (!_formKey.currentState!.validate()) {
                   setState(() => _isSaving = false);
                   ScaffoldMessenger.of(context).showSnackBar(
                     const SnackBar(content: Text('Lütfen zorunlu alanları doldurun'), backgroundColor: Colors.orange),
                   );
                   return;
                 }
                 
                 final data = {
                   'name': _nameController.text,
                   'slug': _slugController.text,
                   'sku': _skuController.text,
                   'description': _descriptionController.text,
                   'price': double.tryParse(_priceController.text) ?? 0.0,
                   'compare_price': double.tryParse(_comparePriceController.text),
                   'stock_quantity': int.tryParse(_stockController.text) ?? 0,
                   'brand_id': _selectedBrandId,
                   'category_id': _selectedCategoryIds.isNotEmpty ? _selectedCategoryIds.first : null,
                   'category_ids': _selectedCategoryIds.toList(),
                   'image_url': _imageUrl,
                   'gallery_urls': _galleryUrls,
                   'is_active': _isActive,
                   'store_id': Provider.of<UserProvider>(context, listen: false).assignedStoreId,
                 };
                 data['stock_status'] = (data['stock_quantity'] as int) <= 0 ? 'out_of_stock' : 'in_stock';
                 
                 final newProduct = await _productRepo.create(data);
                 productId = newProduct.id;
                 
                 ScaffoldMessenger.of(context).showSnackBar(
                   const SnackBar(content: Text('Ürün kaydedildi, varyantlar ekleniyor...'), backgroundColor: Colors.blue, duration: Duration(seconds: 1)),
                 );
               } else {
                 productId = widget.product!.id;
               }
               
               for (var v in variants) {
                  v['product_id'] = productId;
                  // Ensure numeric types
                  if (v['price'] is String) v['price'] = double.tryParse(v['price']) ?? 0.0;
                  if (v['stock'] is String) v['stock'] = int.tryParse(v['stock']) ?? 0;
                  
                  // Map 'stock' to 'stock_quantity' if needed, or update _createVariantAsync to handle it
                  v['stock_quantity'] = v['stock']; 
                  v['stock_status'] = (v['stock_quantity'] as int) > 0 ? 'in_stock' : 'out_of_stock';
                  v['options'] = v['options']; 
                  
                  // Clean payload for DB
                  // Generate Unique SKU (BaseSKU - Option - RandomSuffix) to avoid 409 Conflict
                  final randomSuffix = DateTime.now().microsecondsSinceEpoch.toString().substring(10);
                  var variantSku = '${v['sku']}-$randomSuffix';
                  
                  final variantData = {
                    'product_id': v['product_id'],
                    'name': v['name'],
                    'sku': variantSku,
                    'price': v['price'],
                    'stock_quantity': v['stock_quantity'],
                    'stock_status': v['stock_status'],
                    'options': v['options'],
                    'is_active': v['is_active'],
                  };
                  
                  await _createVariantAsync(variantData);
                  count++;
               }
               ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$count varyant başarıyla oluşturuldu 🚀'), backgroundColor: Colors.green));
             } catch (e) {
               ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red));
             } finally {
               setState(() => _isSaving = false);
             }
          },
        ),
      ],
    );
  }

  Widget _buildProductTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Likit Türü', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(height: 12),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(
              value: 'standard',
              label: Text('Normal Likit'),
              icon: Icon(LucideIcons.droplet),
            ),
            ButtonSegment(
              value: 'salt',
              label: Text('Salt Likit'),
              icon: Icon(LucideIcons.zap),
            ),
            ButtonSegment(
              value: 'disposable',
              label: Text('Puff (Kullan At)'),
              icon: Icon(LucideIcons.battery),
            ),
          ],
          selected: {_selectedProductType},
          onSelectionChanged: (Set<String> newSelection) {
            setState(() {
              _selectedProductType = newSelection.first;
              _applySmartDefaults(_selectedProductType);
            });
          },
          style: ButtonStyle(
            backgroundColor: MaterialStateProperty.resolveWith<Color?>(
              (states) {
                if (states.contains(MaterialState.selected)) {
                  return _selectedProductType == 'salt' 
                      ? AppColors.primary.withOpacity(0.15) 
                      : _selectedProductType == 'disposable'
                          ? Colors.green.shade100
                          : Theme.of(context).primaryColor.withOpacity(0.2);
                }
                return null;
              },
            ),
          ),
        ),
        if (_selectedProductType == 'salt')
          Container(
            margin: const EdgeInsets.only(top: 12),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.slate50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.slate200, width: 0.5),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.info, size: 18, color: AppColors.info),
                const SizedBox(width: 8),
                Expanded(child: Text('Salt Likit seçildiğinde otomatik olarak "Salt Likitler" kategorisi önerilir ve yüksek nikotin seçenekleri önceliklendirilir.', style: TextStyle(fontSize: 12, color: AppColors.slate600))),
              ],
            ),
          ),
      ],
    );
  }

  void _applySmartDefaults(String type) {
    if (_selectedCategoryIds.isNotEmpty) return;

    String? targetSlug;
    if (type == 'salt') targetSlug = 'salt-likitler';
    else if (type == 'standard') targetSlug = 'freebase-likitler'; 
    else if (type == 'disposable') targetSlug = 'kullan-at';

    if (targetSlug != null) {
      final found = _categories.where((c) => c.slug.contains(targetSlug!) || c.name.toLowerCase().contains(targetSlug!.replaceAll('-', ' '))).firstOrNull;
      if (found != null) {
        _selectedCategoryIds.add(found.id);
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('${found.name} kategorisi otomatik seçildi.'), duration: const Duration(seconds: 1)),
         );
      }
    }
  }

  Future<void> _showVariantDialog([ProductVariant? variant]) async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController(text: variant?.name);
    final skuCtrl = TextEditingController(text: variant?.sku);
    final priceCtrl = TextEditingController(text: variant?.price?.toString());
    final stockCtrl = TextEditingController(text: variant?.stockQuantity.toString() ?? '0');
    
    // Attribute Controllers
    final colorCtrl = TextEditingController(text: variant?.options?['color']);
    final sizeCtrl = TextEditingController(text: variant?.options?['size']);
    final nicotineCtrl = TextEditingController(text: variant?.options?['nicotine']);

    bool isActive = variant?.isActive ?? true;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateUi) => AlertDialog(
          title: Text(variant == null ? 'Yeni Varyant' : 'Varyantı Düzenle'),
          content: Container(
            width: 400,
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                     TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'Varyant Adı (Örn: Kırmızı - Small)'),
                      validator: (v) => v?.isEmpty == true ? 'Zorunlu' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: skuCtrl,
                      decoration: const InputDecoration(labelText: 'SKU'),
                      validator: (v) => v?.isEmpty == true ? 'Zorunlu' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: priceCtrl,
                            decoration: const InputDecoration(labelText: 'Fiyat (Opsiyonel)'),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: stockCtrl,
                            decoration: const InputDecoration(labelText: 'Stok'),
                            keyboardType: TextInputType.number,
                            validator: (v) => v?.isEmpty == true ? 'Zorunlu' : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8.0),
                      child: Text('Özellikler', style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                    TextFormField(
                      controller: colorCtrl,
                      decoration: const InputDecoration(labelText: 'Renk (Örn: Kırmızı)'),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: sizeCtrl,
                      decoration: const InputDecoration(labelText: 'Beden (Örn: XL)'),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: nicotineCtrl,
                      decoration: const InputDecoration(labelText: 'Nikotin (Örn: 3mg)'),
                    ),
                    // Smart Nicotine Suggestions
                    if (_selectedProductType == 'salt' || _selectedProductType == 'standard' || _selectedProductType == 'disposable')
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0, bottom: 4.0),
                        child: SizedBox(
                          width: double.infinity,
                          child: Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            alignment: WrapAlignment.start,
                            children: [
                              if (_selectedProductType == 'salt') ...['25mg', '35mg', '50mg'].map((val) => 
                                ActionChip(
                                  label: Text(val, style: const TextStyle(fontSize: 11)),
                                  padding: EdgeInsets.zero,
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => nicotineCtrl.text = val,
                                  backgroundColor: AppColors.primary.withOpacity(0.1),
                                  side: BorderSide(color: AppColors.primary.withOpacity(0.2)),
                                )
                              ),
                              if (_selectedProductType == 'standard') ...['0mg', '3mg', '6mg', '9mg', '12mg'].map((val) => 
                                ActionChip(
                                  label: Text(val, style: const TextStyle(fontSize: 11)),
                                  padding: EdgeInsets.zero,
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => nicotineCtrl.text = val,
                                  backgroundColor: Colors.blue.shade50,
                                  side: BorderSide(color: Colors.blue.shade100),
                                )
                              ),
                              if (_selectedProductType == 'disposable') ...['20mg', '50mg'].map((val) => 
                                ActionChip(
                                  label: Text(val, style: const TextStyle(fontSize: 11)),
                                  padding: EdgeInsets.zero,
                                  visualDensity: VisualDensity.compact,
                                  onPressed: () => nicotineCtrl.text = val,
                                  backgroundColor: Colors.green.shade50,
                                  side: BorderSide(color: Colors.green.shade100),
                                )
                              ),
                            ],
                          ),
                        ),
                      ),
                    const Divider(),
                    const SizedBox(height: 8),
                    SwitchListTile(
                      title: const Text('Aktif'),
                      value: isActive,
                      onChanged: (v) => setStateUi(() => isActive = v),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (formKey.currentState!.validate()) {
                  try {
                    // Build options map
                    final options = <String, dynamic>{};
                    if (colorCtrl.text.isNotEmpty) options['color'] = colorCtrl.text;
                    if (sizeCtrl.text.isNotEmpty) options['size'] = sizeCtrl.text;
                    if (nicotineCtrl.text.isNotEmpty) options['nicotine'] = nicotineCtrl.text;

                    final data = {
                      'product_id': widget.product!.id,
                      'name': nameCtrl.text,
                      'sku': skuCtrl.text,
                      'price': double.tryParse(priceCtrl.text),
                      'stock_quantity': int.parse(stockCtrl.text),
                      'stock_status': int.parse(stockCtrl.text) > 0 ? 'in_stock' : 'out_of_stock',
                      'options': options,
                      'is_active': isActive,
                      'updated_at': DateTime.now().toIso8601String(),
                    };

                    if (variant == null) {
                      await _productRepo.createVariant(data);
                    } else {
                      await _productRepo.updateVariant(variant.id, data);
                    }

                    Navigator.pop(context);
                    _refreshProduct(); // Reload product to get variants
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
                  }
                }
              },
              child: Text(variant == null ? 'Ekle' : 'Güncelle'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteVariant(String id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Varyantı Sil'),
        content: const Text('Bu varyantı silmek istediğinize emin misiniz?'),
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
      await _productRepo.deleteVariant(id);
      _refreshProduct();
    }
  }

  // NEW: Add variant via inline form (popup-free)
  Future<void> _addInlineVariant() async {
    if (_inlineVariantNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Varyant adı boş olamaz'), backgroundColor: Colors.orange),
      );
      return;
    }
    
    final productId = widget.product?.id;
    if (productId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Önce ürünü kaydedin'), backgroundColor: Colors.orange),
      );
      return;
    }
    
    setState(() => _isSaving = true);
    
    try {
      final name = _inlineVariantNameController.text;
      final randomSuffix = DateTime.now().microsecondsSinceEpoch.toString().substring(10);
      final sku = _inlineVariantSkuController.text.isNotEmpty 
          ? _inlineVariantSkuController.text 
          : '${_skuController.text}-${_slugify(name)}-$randomSuffix';
      final price = double.tryParse(_inlineVariantPriceController.text) ?? (double.tryParse(_priceController.text) ?? 0);
      final stock = int.tryParse(_inlineVariantStockController.text) ?? 0;
      final colorHex = _inlineVariantColorController.text.trim();
      
      await _productRepo.createVariant({
        'product_id': productId,
        'name': name,
        'sku': sku,
        'price': price,
        'stock_quantity': stock,
        'stock_status': stock > 0 ? 'in_stock' : 'out_of_stock',
        'is_active': true,
        'options': colorHex.isNotEmpty ? {'colorHex': colorHex} : null, // NEW: Save color in options
      });
      
      // Clear form and hide
      _inlineVariantNameController.clear();
      _inlineVariantSkuController.clear();
      _inlineVariantPriceController.clear();
      _inlineVariantStockController.text = '0';
      _inlineVariantColorController.clear(); // Clear color
      setState(() => _showInlineVariantForm = false);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$name varyantı eklendi ✓'), backgroundColor: Colors.green, duration: const Duration(seconds: 1)),
      );
      
      _refreshProduct();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
      );
    } finally {
      setState(() => _isSaving = false);
    }
  }

  Future<void> _createVariantAsync(Map<String, dynamic> data) async {
    try {
      await _productRepo.createVariant(data);
      if (mounted) _refreshProduct();
    } catch (e) {
      print('Variant creation failed: $e');
      rethrow; // Let the caller handle it
    }
  }

  List<List<T>> _cartesian<T>(List<List<T>> data) {
    if (data.isEmpty) return [[]];
    var first = data.first;
    var rest = _cartesian(data.sublist(1));
    return first.expand((element) => rest.map((List<T> l) => [element, ...l])).toList();
  }

  Future<void> _refreshProduct() async {
    if (widget.product == null) return;
    
    final updatedProduct = await _productRepo.getById(widget.product!.id);
    if (updatedProduct != null && mounted) {
      setState(() {
         // Update variants list
         _variants = updatedProduct.variants ?? [];
         // Auto-update total stock state
         if (_variants.isNotEmpty) {
           _stockController.text = _calculateTotalStock().toString();
         }
      });
    }
  }

  // Parse hex color string to Color for inline preview
  Color _parseColorHex(String hex) {
    if (hex.isEmpty) return AppColors.lightBorder;
    try {
      final cleanHex = hex.replaceAll('#', '').trim();
      if (cleanHex.length == 6) {
        return Color(int.parse('0xFF$cleanHex'));
      }
      return AppColors.lightBorder;
    } catch (_) {
      return AppColors.lightBorder;
    }
  }

  String _formatCurrency(double value) {
    return '₺${value.toStringAsFixed(2)}';
  }

  int _calculateTotalStock() {
    int total = 0;
    for (var v in _variants) {
      if (v.stockQuantity != null) total += v.stockQuantity;
    }
    return total;
  }

  Widget _buildSideSection() {
    return Column(
      children: [
        _buildSectionCard(
          title: 'Durum',
          children: [
            SwitchListTile(
              title: const Text('Aktif'),
              subtitle: const Text('Mağazada görünür'),
              value: _isActive,
              onChanged: (v) => setState(() => _isActive = v),
              activeColor: AppColors.primary,
              contentPadding: EdgeInsets.zero,
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('Öne Çıkan'),
              subtitle: const Text('Anasayfada göster'),
              value: _isFeatured,
              onChanged: (v) => setState(() => _isFeatured = v),
              activeColor: AppColors.primary,
              contentPadding: EdgeInsets.zero,
            ),
            const Divider(),
            SwitchListTile(
              title: const Text('Yeni Ürün'),
              subtitle: const Text('Yeni etiketi göster'),
              value: _isNew,
              onChanged: (v) => setState(() => _isNew = v),
              activeColor: Colors.blue,
              contentPadding: EdgeInsets.zero,
            ),
             const Divider(),
            SwitchListTile(
              title: const Text('Çok Satan'),
              subtitle: const Text('Çok Satan etiketi göster'),
              value: _isBestSeller,
              onChanged: (v) => setState(() => _isBestSeller = v),
              activeColor: Colors.orange,
              contentPadding: EdgeInsets.zero,
            ),
          ],
        ),
        const SizedBox(height: 24),
            _buildSectionCard(
          title: 'Gelişmiş SEO Ayarları',
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.slate50, // Neutral gray instead of blue
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.slate200, width: 0.5),
              ),
              child: Column(
                children: [
                  const Text('Bu alanlar isteğe bağlıdır. Boş bırakılırsa sistem otomatik oluşturur.', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _seoTitleController,
                    label: 'SEO Başlığı (Meta Title)',
                    helperText: 'Örn: Vaporesso GTX One | 40W Pod Mod - HLW Likit',
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField(
                    controller: _seoDescController,
                    label: 'Meta Açıklaması (Description)',
                    helperText: 'Google sonuçlarında görünecek açıklama (Max 160 karakter)',
                    maxLines: 3,
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _buildSectionCard(
          title: 'Organizasyon',
          children: [
            // Multi-Category Selector - INLINE CHECKBOXES
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Kategoriler (${_selectedCategoryIds.length})', 
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
                if (_selectedCategoryIds.isNotEmpty)
                  TextButton(
                    onPressed: () => setState(() => _selectedCategoryIds.clear()),
                    child: const Text('Temizle', style: TextStyle(fontSize: 12)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Container(
               width: double.infinity,
               constraints: const BoxConstraints(maxHeight: 200),
               decoration: BoxDecoration(
                 border: Border.all(color: AppColors.lightBorder),
                 borderRadius: BorderRadius.circular(8),
               ),
               child: _categories.isEmpty
                 ? const Center(child: Padding(
                     padding: EdgeInsets.all(16),
                     child: Text('Yükleniyor...', style: TextStyle(color: Colors.grey)),
                   ))
                 : ListView.builder(
                     shrinkWrap: true,
                     itemCount: _categories.length,
                     itemBuilder: (context, index) {
                       final cat = _categories[index];
                       final isSelected = _selectedCategoryIds.contains(cat.id);
                       final level = cat.parentId == null ? 0 : 1; // Simple hierarchy
                       return CheckboxListTile(
                         value: isSelected,
                         onChanged: (val) => setState(() {
                           if (val == true) {
                             _selectedCategoryIds.add(cat.id);
                           } else {
                             _selectedCategoryIds.remove(cat.id);
                           }
                         }),
                         title: Row(
                           children: [
                             if (level > 0) const SizedBox(width: 16),
                             if (level > 0) Icon(LucideIcons.cornerDownRight, size: 12, color: Colors.grey.shade400),
                             if (level > 0) const SizedBox(width: 4),
                             Expanded(child: Text(cat.name, style: TextStyle(fontSize: 13, fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal))),
                           ],
                         ),
                         dense: true,
                         visualDensity: VisualDensity.compact,
                         controlAffinity: ListTileControlAffinity.leading,
                         activeColor: Theme.of(context).primaryColor,
                         contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                       );
                     },
                   ),
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              value: _selectedBrandId,
              decoration: _inputDecoration('Marka'),
              items: _brands.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name))).toList(),
              onChanged: (v) => setState(() => _selectedBrandId = v),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _buildSectionCard(
          title: 'Envanter',
          children: [
            _buildTextField(
              controller: _skuController,
              label: 'SKU (Stok Kodu)',
              required: true,
            ),
            const SizedBox(height: 16),
            if (_variants.isNotEmpty)
              Container(
                 padding: const EdgeInsets.all(12),
                 decoration: BoxDecoration(
                   color: AppColors.slate50,
                   borderRadius: BorderRadius.circular(8),
                   border: Border.all(color: AppColors.slate200, width: 0.5),
                 ),
                 child: Row(
                   children: [
                      Icon(LucideIcons.alertCircle, color: Colors.orange, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Bu ürünün ${_variants.length} varyasyonu var. Ana stok adedi varyasyonların toplamı (${_calculateTotalStock()}) olarak otomatik güncellenir.', 
                          style: TextStyle(color: AppColors.slate600, fontSize: 13)
                        )
                      ),
                   ],
                 ),
              ),
            const SizedBox(height: 16),
            _buildTextField(
              controller: _stockController,
              label: 'Stok Adedi',
              isNumber: true,
              required: true,
              // Disable if variants exist to avoid conflict
              readOnly: _variants.isNotEmpty, 
              filled: _variants.isNotEmpty,
              fillColor: Colors.grey.shade100,
              helperText: _variants.isNotEmpty ? 'Varyasyonlardan otomatik hesaplanır' : null,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionCard({required String title, required List<Widget> children}) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        color: Colors.white, // Pure white instead of theme.cardColor
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor, width: 0.5),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          ...children,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    bool isNumber = false,
    bool required = false,
    int maxLines = 1,
    String? helperText,
    bool filled = false,
    Color? fillColor,
    bool readOnly = false,
  }) {
    return TextFormField(
      controller: controller,
      readOnly: readOnly,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      maxLines: maxLines,
      validator: required ? (v) => v?.isEmpty == true ? 'Gerekli alan' : null : null,
      decoration: _inputDecoration(label).copyWith(
        helperText: helperText,
        filled: filled,
        fillColor: fillColor,
      ),
    );
  }

  InputDecoration _inputDecoration(String label) {
    final theme = Theme.of(context);
    return InputDecoration(
      labelText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: theme.dividerColor)),
      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: theme.dividerColor)),
      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide(color: theme.primaryColor, width: 2)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      filled: true,
      fillColor: theme.inputDecorationTheme.fillColor ?? theme.cardColor,
    );
  }

  Widget _buildSpecificationsCard() {
    final theme = Theme.of(context);
    return _buildSectionCard(
      title: '🔍 Teknik Özellikler (Filtreleme & Bilgi)',
      children: [
        if (_availableAttributes.isEmpty)
           Padding(
             padding: const EdgeInsets.all(8.0),
             child: Text('Henüz özellik tanımlanmamış. "Özellikler" menüsünden ekleyin.', style: TextStyle(color: Colors.grey.shade600)),
           )
        else
            ..._availableAttributes.map((attr) {
             final selectedSet = _selectedAttributeValues[attr.id] ?? {};
             return Padding(
               padding: const EdgeInsets.only(bottom: 12.0),
               child: Row(
                 crossAxisAlignment: CrossAxisAlignment.center,
                 children: [
                   SizedBox(
                     width: 120, 
                     child: Text(attr.name, style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate700))
                   ),
                   const SizedBox(width: 16),
                   Expanded(
                     child: Wrap(
                       spacing: 8,
                       children: attr.values.map((val) {
                         final isSelected = selectedSet.contains(val.id);
                         return FilterChip(
                           label: Text(val.value),
                           selected: isSelected,
                           onSelected: (selected) {
                             setState(() {
                               if (selected) {
                                  _selectedAttributeValues.putIfAbsent(attr.id, () => {}).add(val.id);
                               } else {
                                  _selectedAttributeValues[attr.id]?.remove(val.id);
                               }
                             });
                           },
                           selectedColor: AppColors.primary.withOpacity(0.2),
                           labelStyle: TextStyle(
                             color: isSelected ? theme.primaryColor : theme.textTheme.bodyMedium?.color,
                             fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
                           ),
                           backgroundColor: theme.cardColor,
                           shape: RoundedRectangleBorder(
                             borderRadius: BorderRadius.circular(6),
                             side: BorderSide(color: isSelected ? theme.primaryColor : theme.dividerColor)
                           ),
                           checkmarkColor: theme.primaryColor,
                         );
                       }).toList(),
                     ),
                   )
                 ],
               ),
             );
          }).toList(),
          
          const Divider(),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(color: theme.primaryColor.withOpacity(0.05), borderRadius: BorderRadius.circular(4)),
            child: Row(
              children: [
                 Icon(LucideIcons.info, size: 16, color: theme.primaryColor),
                 const SizedBox(width: 8),
                 Expanded(child: Text('DİKKAT: Buradan seçilenler sadece bilgi amaçlıdır (Örn: VG/PG oranı). Müşteri bunları değiştiremez. Satın alma seçenekleri (Örn: Nikotin) için yukarıdaki "Varyantlar" kısmını kullanın.', style: TextStyle(fontSize: 12, color: theme.textTheme.bodySmall?.color))),
              ],
            ),
          )
      ],
    );
  }
}
