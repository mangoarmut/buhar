import 'package:flutter/material.dart';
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
  List<VariantGeneratorOption> _variantGeneratorOptions = []; // VARIANT GENERATOR (Action)
  
  bool _isLoadingData = true;
  bool _isSaving = false;
  bool _isUploading = false;
  bool _isUploadingGallery = false;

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
        'category_ids': _selectedCategoryIds, // New Multi-Category payload
        'image_url': _imageUrl,
        'gallery_urls': _galleryUrls,
        'is_active': _isActive,
        'is_bestseller': _isBestSeller,
        'seo_title': _seoTitleController.text.isEmpty ? null : _seoTitleController.text,
        'seo_description': _seoDescController.text.isEmpty ? null : _seoDescController.text,
        'product_type': _selectedProductType,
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
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    // Embedded View - Needs Material/Scaffold ancestor
    return Scaffold(
      backgroundColor: Colors.white, // Match V2 card style or background
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
        key: _formKey,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth > 900;
            
              return Column(
                children: [
                  // Added Header for consistency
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
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.product == null ? 'YENİ ÜRÜN' : 'ÜRÜN DÜZENLE',
                              style: TextStyle(
                                fontSize: 11, 
                                fontWeight: FontWeight.bold, 
                                color: Theme.of(context).primaryColor, 
                                letterSpacing: 1.0
                              )
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.product?.name ?? 'Yeni Ürün Ekle', 
                              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5)
                            ),
                          ],
                        ),
                        // Spacer to push actions to right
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
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    isDesktop 
                        ? Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(flex: 2, child: _buildGeneralSection()),
                              const SizedBox(width: 24),
                              Expanded(flex: 1, child: _buildSideSection()),
                            ],
                          )
                        : Column(
                            children: [
                              _buildGeneralSection(),
                              const SizedBox(height: 24),
                              _buildSideSection(),
                            ],
                          ),
                  ],
                );
            },
          ),
      ), // Form
      ),
    ); // SingleChildScrollView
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
             const SizedBox(height: 24),
             // Product Type Selector Removed (User Request)
          ],
        ),
        const SizedBox(height: 24),
        _buildSectionCard(
          title: 'Medya',
          children: [
            GestureDetector(
              onTap: _isUploading ? null : _pickAndUploadImage,
              child: Container(
                height: 200,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.lightBorder, style: BorderStyle.solid),
                ),
                child: _imageUrl != null
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: NetworkImageWrapper(imageUrl: _imageUrl, fit: BoxFit.cover, borderRadius: 8),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: IconButton(
                              onPressed: () => setState(() => _imageUrl = null),
                              icon: const Icon(LucideIcons.trash2, color: Colors.red),
                              style: IconButton.styleFrom(backgroundColor: Colors.white),
                            ),
                          ),
                        ],
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _isUploading
                              ? const CircularProgressIndicator()
                              : const Icon(LucideIcons.imagePlus, size: 48, color: Colors.grey),
                          const SizedBox(height: 12),
                          const Text('Resim Yüklemek İçin Tıklayın', style: TextStyle(color: Colors.grey)),
                        ],
                      ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        _buildSectionCard(
          title: 'Galeri (${_galleryUrls.length})',
          children: [
            if (_galleryUrls.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('Galeriye henüz resim eklenmemiş.', style: TextStyle(color: Colors.grey)),
                ),
              )
            else
              Container(
                height: 120,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _galleryUrls.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    return Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade300),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: NetworkImageWrapper(imageUrl: _galleryUrls[index], fit: BoxFit.cover, borderRadius: 8),
                          ),
                        ),
                        Positioned(
                          top: 4,
                          right: 4,
                          child: InkWell(
                            onTap: () => setState(() => _galleryUrls.removeAt(index)),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                              child: const Icon(LucideIcons.trash2, size: 14, color: Colors.red),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: _isUploadingGallery ? null : _pickAndUploadGalleryImage,
              icon: _isUploadingGallery 
                  ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(LucideIcons.plus, size: 16),
              label: Text(_isUploadingGallery ? 'Yükleniyor...' : 'Galeriye Ekle'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              ),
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
                    label: 'Karşılaştırma Fiyatı (₺)',
                    isNumber: true,
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 24),
        _buildSpecificationsCard(),
        const SizedBox(height: 24),
        _buildVariantsSection(),
      ],
    );
  }

  void _addVariantOption() async {
    // Show dialog to pick an attribute
    final pickedAttribute = await showDialog<ProductAttribute>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Özellik Seç'),
        children: _availableAttributes.where((attr) => !_variantGeneratorOptions.any((opt) => opt.attributeId == attr.id)).map((attr) {
          return SimpleDialogOption(
            onPressed: () => Navigator.pop(context, attr),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(attr.name),
            ),
          );
        }).toList(),
      ),
    );

    if (pickedAttribute != null) {
      setState(() {
        _variantGeneratorOptions.add(VariantGeneratorOption(
          attributeId: pickedAttribute.id,
          attributeName: pickedAttribute.name,
          selectedValueIds: {},
        ));
      });
    }
  }

  Widget _buildVariantsSection() {
    if (widget.product == null) {
      return _buildSectionCard(
        title: 'Varyantlar',
        children: [
          const Text('Varyant eklemek için önce ürünü kaydedin.', style: TextStyle(color: Colors.grey)),
        ],
      );
    }

    return Column(
      children: [
        _buildSectionCard(
          title: 'Varyant Oluşturucu',
          children: [
             const Text('Ürünün satış seçeneklerini (Örn: Nikotin, Renk) buradan ekleyin.', style: TextStyle(color: Colors.grey, fontSize: 13)),
             const SizedBox(height: 16),
             
             // Dynamic Generator Options List
             ..._variantGeneratorOptions.map((option) {
               final attr = _availableAttributes.firstWhere((a) => a.id == option.attributeId);
               return Container(
                 margin: const EdgeInsets.only(bottom: 16),
                 padding: const EdgeInsets.all(12),
                 decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade300), borderRadius: BorderRadius.circular(8)),
                 child: Column(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Row(
                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
                       children: [
                         Text(option.attributeName, style: const TextStyle(fontWeight: FontWeight.bold)),
                         IconButton(
                           icon: const Icon(LucideIcons.trash2, size: 16, color: Colors.red),
                           onPressed: () {
                             setState(() {
                               _variantGeneratorOptions.remove(option);
                             });
                           },
                         )
                       ],
                     ),
                     Divider(height: 1),
                     const SizedBox(height: 8),
                     Wrap(
                       spacing: 8,
                       children: attr.values.map((v) {
                         final isSelected = option.selectedValueIds.contains(v.id);
                         return FilterChip(
                           label: Text(v.value),
                           selected: isSelected,
                           onSelected: (sel) {
                             setState(() {
                               if (sel) {
                                 option.selectedValueIds.add(v.id);
                               } else {
                                 option.selectedValueIds.remove(v.id);
                               }
                             });
                           },
                           selectedColor: AppColors.primary.withOpacity(0.1),
                           checkmarkColor: AppColors.primary,
                         );
                       }).toList(),
                     )
                   ],
                 ),
               );
             }).toList(),

             OutlinedButton.icon(
               onPressed: _addVariantOption,
               icon: const Icon(LucideIcons.plus, size: 16),
               label: const Text('Seçenek Ekle (Örn: Nikotin)'),
             ),
             const SizedBox(height: 24),
             SizedBox(
               width: double.infinity,
               child: ElevatedButton.icon(
                  onPressed: _generateVariants,
                  icon: const Icon(LucideIcons.sparkles, size: 18),
                  label: const Text('Varyasyonları Oluştur'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white
                  ),
               ),
             )
          ],
        ),

        const SizedBox(height: 24),

        _buildSectionCard(
          title: 'Varyant Listesi (${_variants.length})',
          children: [
        if (_variants.isEmpty)
          const Center(child: Text('Henüz varyant eklenmemiş.', style: TextStyle(color: Colors.grey)))
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _variants.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) {
              final variant = _variants[index];
              return ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(variant.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('SKU: ${variant.sku} | Stok: ${variant.stockQuantity} | Fiyat: ${_formatCurrency(variant.price ?? 0)}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(LucideIcons.edit, size: 18),
                      onPressed: () => _showVariantDialog(variant),
                    ),
                    IconButton(
                      icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.red),
                      onPressed: () => _deleteVariant(variant.id),
                    ),
                  ],
                ),
              );
            },
          ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => _showVariantDialog(),
                icon: const Icon(LucideIcons.plus, size: 16),
                label: const Text('Manuel Tek Ekle'),
              ),
            ),
          ],
        ),
      ],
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
                      ? Colors.purple.shade100 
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
              color: Colors.purple.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.purple.shade200),
            ),
            child: const Row(
              children: [
                Icon(LucideIcons.info, size: 18, color: Colors.purple),
                SizedBox(width: 8),
                Expanded(child: Text('Salt Likit seçildiğinde otomatik olarak "Salt Likitler" kategorisi önerilir ve yüksek nikotin seçenekleri önceliklendirilir.', style: TextStyle(fontSize: 12, color: Colors.purple))),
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
                                  backgroundColor: Colors.purple.shade50,
                                  side: BorderSide(color: Colors.purple.shade100),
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

  void _generateVariants() {
    if (_variantGeneratorOptions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Önce "Seçenek Ekle" butonuna basarak varyasyon seçeneklerini ekleyiniz.')));
      return;
    }

    if (widget.product == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Varyant oluşturmak için önce ürünü kaydediniz.')));
      return;
    }

    // Build the pattern from Generator Options
    List<MapEntry<ProductAttribute, List<AttributeValue>>> pattern = [];
    
    for (var opt in _variantGeneratorOptions) {
      if (opt.selectedValueIds.isEmpty) continue;

      // Find attribute object
      final attr = _availableAttributes.firstWhere((a) => a.id == opt.attributeId, orElse: () => ProductAttribute(id: '', name: 'Unknown', code: 'unknown', values: []));
      if (attr.id.isEmpty) continue;

      // Filter values
      final values = attr.values.where((v) => opt.selectedValueIds.contains(v.id)).toList();
      if (values.isNotEmpty) {
        pattern.add(MapEntry(attr, values));
      }
    }

    if (pattern.isEmpty) {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Seçeneklerin değerlerini (Örn: 3mg) işaretleyiniz.')));
       return;
    }

    int addedCount = 0;

    void backtrack(int index, Map<String, dynamic> options, List<String> names, List<String> skus) {
      if (index == pattern.length) {
         // Generate SKU
         // Use ParentSKU + Option Values
         final skuSuffix = skus.join('_');
         final fullSku = '${_skuController.text}_$skuSuffix';
         
         if (!_variants.any((v) => v.sku == fullSku)) {
           final basePrice = double.tryParse(_priceController.text) ?? 0;
           
           final variantRaw = {
              'product_id': widget.product!.id,
              'name': '${_nameController.text} - ${names.join(' - ')}',
              'sku': fullSku,
              'price': basePrice,
              'stock_quantity': 0,
              'stock_status': 'out_of_stock',
              'options': Map<String, dynamic>.from(options),
              'is_active': true,
           };
           _createVariantAsync(variantRaw);
           addedCount++;
         }
         return;
      }

      final entry = pattern[index];
      final attribute = entry.key;
      final values = entry.value;

      for (var val in values) {
         // Use Attribute Code if available, else name
         final key = attribute.code ?? attribute.name.toLowerCase();
         options[key] = val.value;
         
         names.add(val.value);
         // Clean value for SKU (e.g. "3mg" -> "3MG")
         skus.add(val.value.toUpperCase().replaceAll(RegExp(r'[^A-Z0-9]'), ''));
         
         backtrack(index + 1, options, names, skus);
         
         names.removeLast();
         skus.removeLast();
         options.remove(key);
      }
    }

    backtrack(0, {}, [], []);

    if (addedCount > 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$addedCount varyant sıraya alındı ve oluşturuluyor...')));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bu varyantlar zaten listenizde mevcut.')));
    }
  }

  Future<void> _createVariantAsync(Map<String, dynamic> data) async {
    try {
      await _productRepo.createVariant(data);
      if (mounted) _refreshProduct();
    } catch (e) {
      print('Variant creation failed: $e');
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
      });
    }
  }

  String _formatCurrency(double value) {
    return '₺${value.toStringAsFixed(2)}';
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
                color: Colors.blue.withOpacity(0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.blue.withOpacity(0.2)),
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
            // Multi-Category Selector
            const Text('Kategoriler', style: TextStyle(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 8),
            Container(
               width: double.infinity,
               padding: const EdgeInsets.all(12),
               decoration: BoxDecoration(
                 border: Border.all(color: Colors.grey.shade300),
                 borderRadius: BorderRadius.circular(8),
               ),
               child: Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   if (_selectedCategoryIds.isEmpty)
                     const Text('Hiçbir kategori seçilmedi.', style: TextStyle(color: Colors.grey, fontSize: 13, fontStyle: FontStyle.italic)),
                   
                   if (_selectedCategoryIds.isNotEmpty)
                     Wrap(
                       spacing: 8,
                       runSpacing: 8,
                       children: _selectedCategoryIds.map((id) {
                          final cat = _categories.firstWhere((c) => c.id == id, orElse: () => Category(id: id, name: 'Bilinmeyen', slug: ''));
                          return Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Theme.of(context).primaryColor.withOpacity(0.2)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(cat.name, style: TextStyle(fontSize: 12, color: Theme.of(context).primaryColor, fontWeight: FontWeight.w500)),
                                const SizedBox(width: 4),
                                InkWell(
                                  onTap: () => setState(() => _selectedCategoryIds.remove(id)),
                                  child: Icon(LucideIcons.x, size: 14, color: Theme.of(context).primaryColor),
                                )
                              ],
                            ),
                          );
                       }).toList(),
                     ),

                   const SizedBox(height: 12),
                   SizedBox(
                     width: double.infinity,
                     child: OutlinedButton.icon(
                       onPressed: _showCategorySelectionDialog,
                       icon: const Icon(LucideIcons.list, size: 16),
                       label: const Text('Kategorileri Düzenle/Seç'),
                       style: OutlinedButton.styleFrom(
                         padding: const EdgeInsets.symmetric(vertical: 12),
                         side: const BorderSide(color: Colors.grey),
                       ),
                     ),
                   )
                 ],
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
            _buildTextField(
              controller: _stockController,
              label: 'Stok Adedi',
              isNumber: true,
              required: true,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSectionCard({required String title, required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slate200),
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
  }) {
    return TextFormField(
      controller: controller,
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
    return InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
      enabledBorder: const OutlineInputBorder(),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
    );

  }

  Widget _buildSpecificationsCard() {
    return _buildSectionCard(
      title: 'Ürün Özellikleri (Spesifikasyonlar)',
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
                             color: isSelected ? AppColors.primary : Colors.black87,
                             fontWeight: isSelected ? FontWeight.bold : FontWeight.normal
                           ),
                           backgroundColor: Colors.white,
                           shape: RoundedRectangleBorder(
                             borderRadius: BorderRadius.circular(6),
                             side: BorderSide(color: isSelected ? AppColors.primary : Colors.grey.shade300)
                           ),
                           checkmarkColor: AppColors.primary,
                         );
                       }).toList(),
                     ),
                   )
                 ],
               ),
             );
          }).toList(),
          
          const Divider(),
          Text('Not: Bu özellikler ürün sayfasında "Teknik Özellikler" tablosunda görünür. SEO için önemlidir.', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
      ],
    );
  }
}

class VariantGeneratorOption {
  final String attributeId;
  final String attributeName;
  final Set<String> selectedValueIds;

  VariantGeneratorOption({
    required this.attributeId,
    required this.attributeName,
    required this.selectedValueIds,
  });
}
