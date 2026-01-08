import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../repositories/repositories.dart';
import '../models/models.dart';
import '../services/image_upload_service.dart';
import '../theme/theme_provider.dart';
import '../theme/app_colors.dart';
import '../widgets/widgets.dart';
import '../widgets/side_sheet.dart';
import '../widgets/quick_add_sheets.dart';
import '../widgets/product_variation_generator.dart';
import '../providers/user_provider.dart';

class ProductEditScreen extends StatefulWidget {
  final Product? product;

  const ProductEditScreen({super.key, this.product});

  @override
  State<ProductEditScreen> createState() => _ProductEditScreenState();
}

class _ProductEditScreenState extends State<ProductEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _productRepo = ProductRepository();
  final _brandRepo = BrandRepository();
  final _categoryRepo = CategoryRepository();
  final _attributeRepo = AttributeRepository(); // NEW: For loading attribute presets
  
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
  
  int? _selectedBrandId; // Serverpod int
  List<int> _selectedCategoryIds = []; // Serverpod list<int>
  String? _imageUrl;
  bool _isActive = true;
  
  List<Brand> _brands = [];
  List<Category> _categories = [];
  List<String> _galleryUrls = [];
  List<ProductVariant> _variants = [];
  
  // NEW: Specifications (key-value pairs)
  List<Map<String, String>> _specifications = [];
  
  // NEW: Available attributes from DB for presets
  List<ProductAttribute> _availableAttributes = [];
  
  bool _isLoadingData = true;
  bool _isSaving = false;
  bool _isUploading = false;
  
  // Track locally created product ID for new products
  int? _localProductId; // Serverpod int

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
    _selectedCategoryIds = [];
    if (p?.categoryId != null && p!.categoryId != 0) {
      _selectedCategoryIds.add(p!.categoryId);
    }

    _imageUrl = p?.imageUrl;
    _galleryUrls = List.from(p?.galleryUrls ?? []);
    _isActive = p?.isActive ?? true;
    
    // Specifications not supported in current model
    _specifications = [];
  }

  Future<void> _loadData() async {
    setState(() => _isLoadingData = true);
    try {
      final brands = await _brandRepo.getBrands();
      final categories = await _categoryRepo.getCategories();
      final attributes = await _attributeRepo.getAttributes(); // NEW: Load attributes
      
      if (widget.product != null && widget.product!.id != null) {
        final variants = await _productRepo.getVariants(widget.product!.id!);
        if (mounted) setState(() => _variants = variants);
      }

      if (mounted) {
        setState(() {
          _brands = brands;
          _categories = categories;
          _availableAttributes = attributes; // NEW: Store attributes
          _isLoadingData = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red));
        setState(() => _isLoadingData = false);
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _slugController.dispose();
    _skuController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _comparePriceController.dispose();
    _stockController.dispose();
    _seoTitleController.dispose();
    _seoDescController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingData) {
       return const Scaffold(
         body: Center(child: CircularProgressIndicator()),
       );
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        title: Column(
           crossAxisAlignment: CrossAxisAlignment.start,
           children: [
             Text(
               widget.product == null ? 'Yeni Ürün Ekle' : 'Ürünü Düzenle',
               style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
             ),
             if (widget.product != null)
              Text(widget.product!.name, style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
           ],
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(LucideIcons.arrowLeft, color: Colors.black87),
        ),
        actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Row(
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('İptal'),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton(
                    onPressed: _isSaving ? null : () => _saveProduct(closeOnSave: true),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                    child: _isSaving 
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) 
                        : const Text('Kaydet'),
                  ),
                ],
              ),
            )
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: AppColors.lightBorder, height: 1),
        ),
      ),
      body: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 1400),
          child: Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // LEFT COLUMN (Main Info) - 65%
                  Expanded(
                    flex: 65,
                    child: Column(
                      children: [
                        _buildBasicInfoCard(),
                        const SizedBox(height: 24),
                        _buildMediaCard(),
                        const SizedBox(height: 24),
                        _buildPricingCard(),
                        const SizedBox(height: 24),
                        _buildVariantsCard(),
                      ],
                    ),
                  ),
                  const SizedBox(width: 24),
                  // RIGHT COLUMN (Sidebar) - 35%
                  Expanded(
                    flex: 35,
                    child: Column(
                      children: [
                        _buildOrganizationCard(),
                        const SizedBox(height: 24),
                        _buildSpecificationsCard(), // NEW: Özellikler
                        const SizedBox(height: 24),
                        _buildVisibilityCard(),
                        const SizedBox(height: 24),
                        _buildSeoCard(),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // --- CARD WIDGETS ---

  Widget _buildBasicInfoCard() {
    return _buildSectionCard(
      title: 'Temel Bilgiler',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTextField(
            label: 'Ürün Adı',
            controller: _nameController,
            required: true,
            hint: 'Örn: Nasty Juice - Cush Man',
            onChanged: (val) {
              if (widget.product == null) {
                _slugController.text = val.toLowerCase()
                    .replaceAll(' ', '-')
                    .replaceAll('ı', 'i')
                    .replaceAll('ğ', 'g')
                    .replaceAll('ü', 'u')
                    .replaceAll('ş', 's')
                    .replaceAll('ö', 'o')
                    .replaceAll('ç', 'c')
                    .replaceAll(RegExp(r'[^a-z0-9-]'), '');
              }
            }
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildTextField(
                  label: 'SKU (Stok Kodu)',
                  controller: _skuController,
                  hint: 'Örn: NST-CSH-001',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: _buildTextField(
                  label: 'URL Slug',
                  controller: _slugController,
                  hint: 'nasty-juice-cush-man',
                  helper: 'Otomatik oluşturulur',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildTextField(
            label: 'Kurdela (Ribbon)', 
            hint: 'Örn: Yeni, %20 İndirim, Tükendi',
            helper: 'Ürün kartının üzerinde görünecek etiket',
          ),
          const SizedBox(height: 16),
          const Text('Açıklama', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.slate700)),
          const SizedBox(height: 8),
          Container(
             height: 200,
             decoration: BoxDecoration(
               border: Border.all(color: AppColors.lightBorder),
               borderRadius: BorderRadius.circular(8),
             ),
             child: TextField(
               controller: _descriptionController,
               maxLines: null,
               decoration: const InputDecoration(
                 border: InputBorder.none,
                 contentPadding: EdgeInsets.all(12),
                 hintText: 'Ürün açıklamasını buraya girin...',
               ),
             ),
          ),
        ],
      ),
    );
  }

  Widget _buildMediaCard() {
    return _buildSectionCard(
      title: 'Görüntüler ve Videolar',
      action: TextButton.icon(
        onPressed: () {}, // TODO: Implement Helper
        icon: const Icon(LucideIcons.imagePlus, size: 16),
        label: const Text('Medya Ekle'),
      ),
      child: Column(
        children: [
          if (_imageUrl != null) 
             Container(
               height: 200,
               width: double.infinity,
               decoration: BoxDecoration(
                 color: Colors.grey.shade50,
                 borderRadius: BorderRadius.circular(8),
                 border: Border.all(color: AppColors.lightBorder),
               ),
               child: Stack(
                 children: [
                   Center(
                     child: Image.network(_imageUrl!, fit: BoxFit.contain),
                   ),
                   Positioned(
                     top: 8, right: 8,
                     child: IconButton(
                       onPressed: () => setState(() => _imageUrl = null),
                       icon: const Icon(LucideIcons.trash2, color: Colors.red),
                       style: IconButton.styleFrom(backgroundColor: Colors.white),
                     ),
                   ),
                   Positioned(
                     bottom: 8, left: 8,
                     child: Container(
                       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                       decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(4)),
                       child: const Text('Ana Görsel', style: TextStyle(color: Colors.white, fontSize: 12)),
                     ),
                   ),
                 ],
               ),
             )
          else
            InkWell(
              onTap: _pickImage,
              child: Container(
                height: 150,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.lightBorder, style: BorderStyle.solid), // Dashed border would be nice
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(LucideIcons.uploadCloud, size: 40, color: Colors.grey),
                    SizedBox(height: 12),
                    Text('Görsel Yüklemek İçin Tıklayın', style: TextStyle(color: Colors.grey)),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPricingCard() {
    return _buildSectionCard(
      title: 'Fiyatlandırma',
      child: Row(
        children: [
          Expanded(
            child: _buildTextField(
              label: 'Fiyat',
              controller: _priceController,
              required: true,
              prefix: '₺',
              keyboardType: TextInputType.number,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: _buildTextField(
              label: 'Üstü Çizili Fiyat',
              controller: _comparePriceController,
              prefix: '₺',
              keyboardType: TextInputType.number,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVariantsCard() {
    return _buildSectionCard(
      title: 'Ürün Seçenekleri',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Renk, beden veya diğer seçenekleri ekleyin.', style: TextStyle(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 16),
          
          if (_variants.isEmpty)
            ProductVariationGenerator(
              parentSku: _skuController.text,
              parentPrice: double.tryParse(_priceController.text),
              onGenerate: (variants) async {
                setState(() => _isSaving = true);
                try {
                  if (widget.product == null) {
                     await _saveProduct(closeOnSave: false);
                  }
                  
                   _handleVariantGeneration(variants);
                } catch (e) {
                   ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
                } finally {
                   setState(() => _isSaving = false);
                }
              },
            )
          else
             Column(
               children: [
                 // Blue info banner
                 Container(
                   padding: const EdgeInsets.all(12),
                   margin: const EdgeInsets.only(bottom: 16),
                   decoration: BoxDecoration(
                     color: Colors.blue.shade50,
                     borderRadius: BorderRadius.circular(8),
                     border: Border.all(color: Colors.blue.shade200),
                   ),
                   child: Row(
                     children: [
                       Icon(LucideIcons.info, color: Colors.blue.shade700, size: 18),
                       const SizedBox(width: 12),
                       Expanded(
                         child: Text(
                           'Her varyantın fiyat ve stok bilgisini aşağıdan düzenleyebilirsiniz. Değişiklikler otomatik kaydedilmez - "Kaydet" butonuna basın.',
                           style: TextStyle(color: Colors.blue.shade800, fontSize: 12),
                         ),
                       ),
                     ],
                   ),
                 ),
                 // Variant header row
                 Container(
                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                   decoration: BoxDecoration(
                     color: Colors.grey.shade100,
                     borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                   ),
                   child: Row(
                     children: [
                       const Expanded(flex: 3, child: Text('Varyant', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                       const Expanded(flex: 2, child: Text('SKU', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                       const Expanded(flex: 2, child: Text('Fiyat (₺)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                       const Expanded(flex: 2, child: Text('Stok', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                       const SizedBox(width: 40),
                     ],
                   ),
                 ),
                 // Variant rows with inline editing
                 ListView.builder(
                   shrinkWrap: true,
                   physics: const NeverScrollableScrollPhysics(),
                   itemCount: _variants.length,
                   itemBuilder: (context, index) {
                     final v = _variants[index];
                     return Container(
                       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                       decoration: BoxDecoration(
                         border: Border(bottom: BorderSide(color: AppColors.lightBorder)),
                       ),
                       child: Row(
                         children: [
                           // Variant Name
                           Expanded(
                             flex: 3,
                             child: Text(v.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                           ),
                           // SKU
                           Expanded(
                             flex: 2,
                             child: Text(v.sku, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                           ),
                           // Price with +/- buttons
                           Expanded(
                             flex: 2,
                             child: Row(
                               mainAxisSize: MainAxisSize.min,
                               children: [
                                 InkWell(
                                   onTap: () => _adjustVariantPrice(index, -10),
                                   child: Container(
                                     padding: const EdgeInsets.all(4),
                                     decoration: BoxDecoration(
                                       color: Colors.red.shade50,
                                       borderRadius: BorderRadius.circular(4),
                                     ),
                                     child: const Icon(LucideIcons.minus, size: 14, color: Colors.red),
                                   ),
                                 ),
                                 Padding(
                                   padding: const EdgeInsets.symmetric(horizontal: 8),
                                   child: Text('₺${(v.price ?? 0).toStringAsFixed(0)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                 ),
                                 InkWell(
                                   onTap: () => _adjustVariantPrice(index, 10),
                                   child: Container(
                                     padding: const EdgeInsets.all(4),
                                     decoration: BoxDecoration(
                                       color: Colors.green.shade50,
                                       borderRadius: BorderRadius.circular(4),
                                     ),
                                     child: const Icon(LucideIcons.plus, size: 14, color: Colors.green),
                                   ),
                                 ),
                               ],
                             ),
                           ),
                           // Stock with +/- buttons
                           Expanded(
                             flex: 2,
                             child: Row(
                               mainAxisSize: MainAxisSize.min,
                               children: [
                                 InkWell(
                                   onTap: () => _adjustVariantStock(index, -1),
                                   child: Container(
                                     padding: const EdgeInsets.all(4),
                                     decoration: BoxDecoration(
                                       color: Colors.orange.shade50,
                                       borderRadius: BorderRadius.circular(4),
                                     ),
                                     child: const Icon(LucideIcons.minus, size: 14, color: Colors.orange),
                                   ),
                                 ),
                                 Padding(
                                   padding: const EdgeInsets.symmetric(horizontal: 8),
                                   child: Text('${v.stockQuantity}', style: TextStyle(color: v.stockQuantity > 0 ? Colors.green : Colors.red)),
                                 ),
                                 InkWell(
                                   onTap: () => _adjustVariantStock(index, 1),
                                   child: Container(
                                     padding: const EdgeInsets.all(4),
                                     decoration: BoxDecoration(
                                       color: Colors.blue.shade50,
                                       borderRadius: BorderRadius.circular(4),
                                     ),
                                     child: const Icon(LucideIcons.plus, size: 14, color: Colors.blue),
                                   ),
                                 ),
                               ],
                             ),
                           ),
                           // Delete button
                           IconButton(
                             icon: const Icon(LucideIcons.trash2, size: 16, color: Colors.red),
                             onPressed: v.id != null ? () => _deleteVariant(v.id!) : null,
                             tooltip: 'Sil',
                           ),
                         ],
                       ),
                     );
                   },
                 ),
                 const SizedBox(height: 16),
                 // Bulk actions row
                 Wrap(
                   spacing: 8,
                   runSpacing: 8,
                   children: [
                     OutlinedButton.icon(
                       onPressed: () => _applyPercentageToAll(10),
                       icon: const Icon(LucideIcons.trendingUp, size: 16),
                       label: const Text('+10%'),
                       style: OutlinedButton.styleFrom(foregroundColor: Colors.green),
                     ),
                     OutlinedButton.icon(
                       onPressed: () => _applyPercentageToAll(-10),
                       icon: const Icon(LucideIcons.trendingDown, size: 16),
                       label: const Text('-10%'),
                       style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                     ),
                     OutlinedButton.icon(
                       onPressed: () {
                         showDialog(context: context, builder: (ctx) => AlertDialog(
                           title: const Text('Varyasyonları Sıfırla'),
                           content: const Text('Tüm varyasyonları silip yeniden oluşturmak ister misiniz?'),
                           actions: [
                             TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('İptal')),
                             TextButton(onPressed: () {
                                Navigator.pop(ctx);
                                _deleteAllVariants();
                             }, child: const Text('Evet, Sil', style: TextStyle(color: Colors.red))),
                           ],
                         ));
                       },
                       icon: const Icon(LucideIcons.refreshCw, size: 16),
                       label: const Text('Yeniden Oluştur'),
                     ),
                   ],
                 ),
               ],
             ),
        ],
      ),
    );
  }

  Future<void> _handleVariantGeneration(List<Map<String, dynamic>> variants) async {
    final productId = widget.product?.id ?? _localProductId;
    
    if (productId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ürün ID bulunamadı. Lütfen tekrar deneyin.')));
      return;
    }

    int count = 0;
    try {
      for (var v in variants) {
        final randomSuffix = DateTime.now().microsecondsSinceEpoch.toString().substring(10);
        
        final variant = ProductVariant(
          productId: productId,
          name: v['name'],
          sku: v['sku'].isNotEmpty ? v['sku'] : '${_skuController.text}-${v['name']}-$randomSuffix',
          price: (v['price'] as num).toDouble(),
          stockQuantity: v['stock'] as int,
          stockStatus: (v['stock'] as int) > 0 ? StockStatus.inStock : StockStatus.outOfStock,
          options: v['options'],
          isActive: v['is_active'] ?? true,
        );
        
        await _productRepo.createVariant(variant);
        count++;
      }
      
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$count varyant oluşturuldu 🚀'), backgroundColor: Colors.green));
      _loadData(); 
      
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Varyant hatası: $e'), backgroundColor: Colors.red));
    }
  }

  Future<void> _deleteVariant(int id) async {
    try {
      await _productRepo.deleteVariant(id);
      _loadData(); 
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Silme hatası: $e')));
    }
  }

  Future<void> _deleteAllVariants() async {
    setState(() => _isSaving = true);
    try {
      for (var v in _variants) {
        if (v.id != null) {
          await _productRepo.deleteVariant(v.id!);
        }
      }
      _loadData();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Silme hatası: $e')));
    } finally {
      setState(() => _isSaving = false);
    }
  }

  // NEW: Adjust single variant price by delta
  void _adjustVariantPrice(int index, double delta) {
    setState(() {
      final v = _variants[index];
      final currentPrice = (v.price ?? 0).toDouble();
      final newPrice = (currentPrice + delta).clamp(0.0, double.infinity);
      _variants[index] = v.copyWith(price: newPrice);
    });
  }

  // NEW: Adjust single variant stock by delta
  void _adjustVariantStock(int index, int delta) {
    setState(() {
      final v = _variants[index];
      final currentStock = (v.stockQuantity ?? 0).toInt(); // Ensure int
      final newStock = (currentStock + delta).clamp(0, 99999);
      _variants[index] = v.copyWith(stockQuantity: newStock);
    });
  }

  // NEW: Apply percentage change to all variants
  void _applyPercentageToAll(double percent) {
    setState(() {
      for (int i = 0; i < _variants.length; i++) {
        final v = _variants[i];
        final newPrice = ((v.price ?? 0) * (1 + percent / 100)).clamp(0.0, double.infinity);
        _variants[i] = v.copyWith(price: newPrice);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Tüm varyantlara ${percent > 0 ? '+' : ''}${percent.toInt()}% uygulandı'), backgroundColor: Colors.blue),
    );
  }


  Widget _buildOrganizationCard() {
    return _buildSectionCard(
      title: 'Kategoriler',
      child: Column(
        children: [
           Row(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               Expanded(
                 child: Wrap(
                   spacing: 8,
                   children: _categories.map((c) {
                     final isSelected = _selectedCategoryIds.contains(c.id);
                     return FilterChip(
                       label: Text(c.name),
                       selected: isSelected,
                       onSelected: (val) {
                         if (c.id == null) return;
                         setState(() {
                           if (val) {
                             _selectedCategoryIds.add(c.id!);
                           } else {
                             _selectedCategoryIds.remove(c.id!);
                           }
                         });
                       },
                     );
                   }).toList(),
                 ),
               ),
               IconButton(
                 icon: const Icon(LucideIcons.plusCircle, color: AppColors.primary),
                 tooltip: 'Hızlı Kategori Ekle',
                 onPressed: () {
                   SideSheet.show(
                     context: context,
                     width: 400,
                     child: QuickCategoryAddSheet(
                       onSaved: (Category newCategory) {
                         if (newCategory.id != null) {
                           setState(() {
                             _categories.add(newCategory);
                             // Auto-select the newly created category
                             _selectedCategoryIds.add(newCategory.id!);
                           });
                           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${newCategory.name} eklendi ve seçildi.')));
                         }
                       },
                     ),
                   );
                 },
               ),
             ],
           ),
           const SizedBox(height: 24),
           const Divider(),
           const SizedBox(height: 16),
           Row(
             children: [
               Expanded(
                 child: DropdownButtonFormField<int?>(
                   value: _selectedBrandId,
                   decoration: const InputDecoration(
                     labelText: 'Marka',
                     border: OutlineInputBorder(),
                     contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                   ),
                   items: [
                     const DropdownMenuItem(value: null, child: Text('Seçiniz')),
                     ..._brands.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name))),
                   ],
                   onChanged: (val) => setState(() => _selectedBrandId = val),
                 ),
               ),
               const SizedBox(width: 8),
               IconButton(
                 icon: const Icon(LucideIcons.plusCircle, color: AppColors.primary),
                 tooltip: 'Hızlı Marka Ekle',
                 onPressed: () {
                   SideSheet.show(
                     context: context,
                     width: 400,
                     child: QuickBrandAddSheet(
                       onSaved: (Brand newBrand) {
                         setState(() {
                           _brands.add(newBrand);
                           _selectedBrandId = newBrand.id;
                         });
                         ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${newBrand.name} eklendi ve seçildi.')));
                       },
                     ),
                   );
                 },
               ),
             ],
           ),
        ],
      ),
    );
  }

  // NEW: Specifications (Özellikler) Card
  Widget _buildSpecificationsCard() {
    return _buildSectionCard(
      title: 'Özellikler',
      action: TextButton.icon(
        onPressed: () => setState(() => _specifications.add({'key': '', 'value': ''})),
        icon: const Icon(LucideIcons.plus, size: 16),
        label: const Text('Ekle'),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Quick preset chips from database
          if (_availableAttributes.isEmpty)
            const Text('Özellikler yükleniyor...', style: TextStyle(color: Colors.grey, fontSize: 12))
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                // Show each attribute as a chip that expands to show values
                ..._availableAttributes.map((attr) => PopupMenuButton<AttributeValue>(
                  tooltip: attr.name,
                  onSelected: (value) {
                    setState(() => _specifications.add({'key': attr.name, 'value': value.value}));
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('${attr.name}: ${value.value} eklendi'), duration: const Duration(seconds: 1)),
                    );
                  },
                  itemBuilder: (context) => attr.values.isNotEmpty
                      ? attr.values.map((v) => PopupMenuItem<AttributeValue>(
                          value: v,
                          child: Row(
                            children: [
                              if (v.colorHex != null) ...[
                                Container(
                                  width: 16, height: 16,
                                  decoration: BoxDecoration(
                                    color: Color(int.parse('0xFF${v.colorHex!.replaceAll('#', '')}')),
                                    borderRadius: BorderRadius.circular(4),
                                    border: Border.all(color: AppColors.lightBorder),
                                  ),
                                ),
                                const SizedBox(width: 8),
                              ],
                              Text(v.value),
                            ],
                          ),
                        )).toList()
                      : [const PopupMenuItem(enabled: false, child: Text('Değer yok'))],
                  child: Chip(
                    avatar: const Icon(LucideIcons.zap, size: 14),
                    label: Text(attr.name, style: const TextStyle(fontSize: 12)),
                    backgroundColor: Colors.blue.shade50,
                  ),
                )),
                // Manual add button
                ActionChip(
                  avatar: const Icon(LucideIcons.plus, size: 14),
                  label: const Text('Özel...', style: TextStyle(fontSize: 12)),
                  onPressed: () => setState(() => _specifications.add({'key': '', 'value': ''})),
                ),
              ],
            ),
          const SizedBox(height: 16),
          
          if (_specifications.isEmpty)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.lightBorder),
              ),
              child: const Center(
                child: Text('Henüz özellik eklenmedi. Yukarıdaki "Ekle" butonuna tıklayın.', 
                  style: TextStyle(color: Colors.grey)),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _specifications.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                return Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: _specifications[index]['key'],
                        decoration: const InputDecoration(
                          labelText: 'Özellik Adı',
                          hintText: 'Örn: Nikotin',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (v) => _specifications[index]['key'] = v,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      flex: 2,
                      child: TextFormField(
                        initialValue: _specifications[index]['value'],
                        decoration: const InputDecoration(
                          labelText: 'Değer',
                          hintText: 'Örn: 3mg',
                          isDense: true,
                          border: OutlineInputBorder(),
                        ),
                        onChanged: (v) => _specifications[index]['value'] = v,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.red),
                      onPressed: () => setState(() => _specifications.removeAt(index)),
                      tooltip: 'Sil',
                    ),
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildPresetChip(String key, String defaultValue) {
    return ActionChip(
      avatar: const Icon(LucideIcons.zap, size: 14),
      label: Text(key, style: const TextStyle(fontSize: 12)),
      onPressed: () {
        setState(() => _specifications.add({'key': key, 'value': defaultValue}));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$key eklendi'), duration: const Duration(seconds: 1)),
        );
      },
    );
  }

  Widget _buildVisibilityCard() {
    return _buildSectionCard(
      title: 'Görünürlük',
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('Online Mağazada Göster'),
            subtitle: const Text('Ürün satışa açık olur'),
            value: _isActive,
            onChanged: (val) => setState(() => _isActive = val),
            contentPadding: EdgeInsets.zero,
          ),
          const Divider(),
          _buildTextField(
            label: 'Stok Miktarı',
            controller: _stockController,
            keyboardType: TextInputType.number,
          ),
        ],
      ),
    );
  }

  Widget _buildSeoCard() {
    return _buildSectionCard(
      title: 'Pazarlama ve SEO',
      child: Column(
        children: [
          _buildTextField(label: 'SEO Başlığı', controller: _seoTitleController),
          const SizedBox(height: 12),
          _buildTextField(label: 'SEO Açıklaması', controller: _seoDescController, maxLines: 3),
        ],
      ),
    );
  }

  // --- HELPERS ---

  Widget _buildSectionCard({required String title, required Widget child, Widget? action}) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppColors.slate900)),
              if (action != null) action,
            ],
          ),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }

  Widget _buildTextField({
    required String label, 
    TextEditingController? controller,
    bool required = false,
    String? hint,
    String? helper,
    String? prefix,
    TextInputType? keyboardType,
    int maxLines = 1,
    Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppColors.slate700)),
            if (required) const Text(' *', style: TextStyle(color: Colors.red)),
            if (helper != null) 
              Tooltip(
                message: helper,
                child: const Padding(
                  padding: EdgeInsets.only(left: 6),
                  child: Icon(LucideIcons.info, size: 14, color: Colors.grey),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          onChanged: onChanged,
          validator: required ? (v) => v?.isEmpty == true ? 'Zorunlu alan' : null : null,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            prefixText: prefix,
            isDense: true,
            hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.lightBorder),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: AppColors.lightBorder),
            ),
            focusedBorder: const OutlineInputBorder(
              borderRadius: BorderRadius.all(Radius.circular(8)),
              borderSide: BorderSide(color: AppColors.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
        ),
      ],
    );
  }

  Future<void> _pickImage() async {
    setState(() => _isUploading = true);
    try {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final bytes = await image.readAsBytes();
        final url = await _uploadService.uploadImage(
          bytes, 
          image.name, 
          contentType: image.mimeType ?? 'image/jpeg'
        );
        if (url != null) {
          setState(() {
            _imageUrl = url;
          });
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
    } finally {
      setState(() => _isUploading = false);
    }
  }

  Future<void> _saveProduct({bool closeOnSave = true}) async {
    if (!_formKey.currentState!.validate()) {
       ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen zorunlu alanları doldurun'), backgroundColor: Colors.orange));
       throw Exception('Validation failed'); 
    }
    
    final existingId = widget.product?.id ?? _localProductId;
    
    setState(() => _isSaving = true);
    
    try {
      final storeIdStr = Provider.of<UserProvider>(context, listen: false).assignedStoreId;
      final storeId = int.tryParse(storeIdStr ?? '0') ?? 0;
      
      final stockQty = int.tryParse(_stockController.text) ?? 0;
      final stockStatus = stockQty > 0 ? StockStatus.inStock : StockStatus.outOfStock;

      final product = Product(
        id: existingId,
        name: _nameController.text,
        slug: _slugController.text.isNotEmpty ? _slugController.text : _nameController.text.toLowerCase().replaceAll(' ', '-'),
        sku: _skuController.text,
        description: _descriptionController.text,
        price: double.tryParse(_priceController.text) ?? 0.0,
        comparePrice: double.tryParse(_comparePriceController.text),
        stockQuantity: stockQty,
        stockStatus: stockStatus,
        brandId: _selectedBrandId ?? 0, // Serverpod int
        categoryId: _selectedCategoryIds.isNotEmpty ? _selectedCategoryIds.first : 0, // Serverpod int
        imageUrl: _imageUrl,
        galleryUrls: _galleryUrls,
        isActive: _isActive,
        storeId: storeId,
        /* specifications: _specifications.isNotEmpty 
            ? { for (var spec in _specifications.where((s) => s['key']?.isNotEmpty == true)) spec['key']!: spec['value'] ?? '' }
            : null, */
        seoTitle: _seoTitleController.text.isNotEmpty ? _seoTitleController.text : null,
        seoDescription: _seoDescController.text.isNotEmpty ? _seoDescController.text : null,
        // Default values for other fields if needed
        isFeatured: false,
        costPrice: 0.0,
      );
      
      if (existingId == null) {
        final newProduct = await _productRepo.create(product);
        _localProductId = newProduct.id;
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ürün oluşturuldu, düzenlemeye devam edebilirsiniz.'), backgroundColor: Colors.green));
      } else {
        await _productRepo.update(product);
        if (!closeOnSave) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Değişiklikler kaydedildi.'), backgroundColor: Colors.green));
        }
      }
      
      if (closeOnSave) {
        if (mounted) Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ürün başarıyla kaydedildi ✅'), backgroundColor: Colors.green));
      }
      
    } catch (e) {
      if (closeOnSave) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red));
      }
      rethrow; 
    } finally {
      setState(() => _isSaving = false);
    }
  }
}
