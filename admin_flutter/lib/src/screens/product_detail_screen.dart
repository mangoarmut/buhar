import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:image_picker/image_picker.dart';
import '../repositories/repositories.dart';
import 'package:provider/provider.dart';
import '../models/models.dart'; // Exports Serverpod Models
import '../services/image_upload_service.dart';
import '../theme/theme_provider.dart';
import '../widgets/admin_layout.dart';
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
  
  List<Category> _categories = [];
  List<Brand> _brands = [];
  int? _selectedCategoryId;
  int? _selectedBrandId;
  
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
  
  String _imageUrl = '';
  List<String> _galleryUrls = [];
  bool _isActive = true;
  
  // Variants (Serverpod Model)
  List<ProductVariant> _variants = [];
  
  bool _isLoadingData = false;
  bool _isSaving = false;
  bool _isUploading = false;
  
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
    _loadMetadata();
  }
  
  Future<void> _loadMetadata() async {
    try {
      final categories = await _categoryRepo.getCategories();
      final brands = await _brandRepo.getBrands();
      if (mounted) {
        setState(() {
          _categories = categories;
          _brands = brands;
        });
      }
    } catch (e) {
      print('Error loading metadata: $e');
    }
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
    
    _imageUrl = p?.imageUrl ?? '';
    _galleryUrls = List.from(p?.galleryUrls ?? []);
    _variants = List.from(p?.variants ?? []);
    _isActive = p?.isActive ?? true;
    _selectedCategoryId = p?.categoryId;
    _selectedBrandId = p?.brandId;

    // Auto-generate logic
    _nameController.addListener(() {
      if (widget.product == null) {
        final slug = _slugify(_nameController.text);
        _slugController.text = slug;
        // _skuController.text = slug.toUpperCase().replaceAll('-', '_'); // Optional
      }
    });
  }

  String _slugify(String text) {
    return text.toLowerCase().replaceAll(' ', '-').replaceAll(RegExp(r'[^a-z0-9-]'), '');
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);

    try {
        final name = _nameController.text;
        final slug = _slugController.text.isEmpty ? _slugify(name) : _slugController.text;
        final price = double.tryParse(_priceController.text) ?? 0.0;
        final stock = int.tryParse(_stockController.text) ?? 0;
        final sku = _skuController.text;

        // Auto Status
        final stockStatus = stock <= 0 ? StockStatus.outOfStock : stock <= 10 ? StockStatus.lowStock : StockStatus.inStock;

        if (widget.product == null) {
          // Create
          final newProduct = Product(
            storeId: 1, // Default store ID
            name: name,
            slug: slug,
            sku: sku,
            categoryId: _selectedCategoryId ?? 0,
            description: _descriptionController.text,
            price: price,
            comparePrice: double.tryParse(_comparePriceController.text),
            stockQuantity: stock,
            stockStatus: stockStatus,
            imageUrl: _imageUrl,
            galleryUrls: _galleryUrls,
            isActive: _isActive,
            seoTitle: _seoTitleController.text,
            seoDescription: _seoDescController.text,
            brandId: _selectedBrandId ?? 0,
          );
          
          final created = await _productRepo.create(newProduct);
          
          // Create Variants if any (Wait, UI for creating variants not implemented yet in this simplified version)
          // Ideally we save variants after product creation.
        
        } else {
          // Update
          final p = widget.product!;
          p.name = name;
          p.slug = slug;
          p.sku = sku;
          p.description = _descriptionController.text;
          p.price = price;
          p.comparePrice = double.tryParse(_comparePriceController.text);
          p.stockQuantity = stock;
          p.stockStatus = stockStatus;
          p.imageUrl = _imageUrl;
          p.galleryUrls = _galleryUrls;
          p.isActive = _isActive;
          p.seoTitle = _seoTitleController.text;
          p.seoDescription = _seoDescController.text;
          p.categoryId = _selectedCategoryId ?? 0;
          p.brandId = _selectedBrandId ?? 0;
          // p.specifications = {}; // Removed from model
          
          await _productRepo.update(p);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ürün kaydedildi ✅'), backgroundColor: Colors.green));
          widget.onBack();
        }

    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red));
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
              final url = await _uploadService.uploadImage(bytes, pickedFile.name, contentType: pickedFile.mimeType ?? 'image/jpeg');
              if (url != null) setState(() => _imageUrl = url);
          } catch(e) {
              // ignore
          } finally {
              setState(() => _isUploading = false);
          }
      }
  }

  @override
  Widget build(BuildContext context) {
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
                   IconButton(onPressed: widget.onBack, icon: const Icon(LucideIcons.arrowLeft)),
                   const SizedBox(width: 16),
                   Text(widget.product == null ? 'Yeni Ürün' : 'Ürün Düzenle', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                   const Spacer(),
                   ElevatedButton.icon(
                     onPressed: _isSaving ? null : _saveProduct,
                     icon: const Icon(LucideIcons.save, size: 18),
                     label: Text(_isSaving ? 'Kaydediliyor...' : 'Kaydet'),
                   )
                 ],
               ),
               const SizedBox(height: 24),
               
               // Fields
               TextFormField(controller: _nameController, decoration: const InputDecoration(labelText: 'Ürün Adı')),
               const SizedBox(height: 16),
               Row(
                 children: [
                   Expanded(child: TextFormField(controller: _skuController, decoration: const InputDecoration(labelText: 'SKU'))),
                   const SizedBox(width: 16),
                   Expanded(child: TextFormField(controller: _slugController, decoration: const InputDecoration(labelText: 'Slug'))),
                 ],
               ),
               const SizedBox(height: 16),
               TextFormField(controller: _descriptionController, decoration: const InputDecoration(labelText: 'Açıklama'), maxLines: 3),
               const SizedBox(height: 16),
               Row(
                 children: [
                   Expanded(child: TextFormField(controller: _priceController, decoration: const InputDecoration(labelText: 'Fiyat'), keyboardType: TextInputType.number)),
                   const SizedBox(width: 16),
                   Expanded(child: TextFormField(controller: _stockController, decoration: const InputDecoration(labelText: 'Stok'), keyboardType: TextInputType.number)),
                 ],
               ),
               
               const SizedBox(height: 16),
               _buildImageSection(),

               const SizedBox(height: 16),
               Row(
                 children: [
                   Expanded(
                     child: DropdownButtonFormField<int>(
                       value: _selectedCategoryId,
                       decoration: const InputDecoration(labelText: 'Kategori'),
                       items: _categories.map((c) => DropdownMenuItem(value: c.id, child: Text(c.name))).toList(),
                       onChanged: (val) => setState(() => _selectedCategoryId = val),
                     ),
                   ),
                   const SizedBox(width: 16),
                   Expanded(
                     child: DropdownButtonFormField<int>(
                       value: _selectedBrandId,
                       decoration: const InputDecoration(labelText: 'Marka'),
                       items: _brands.map((b) => DropdownMenuItem(value: b.id, child: Text(b.name))).toList(),
                       onChanged: (val) => setState(() => _selectedBrandId = val),
                     ),
                   ),
                 ],
               ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImageSection() {
      return Row(
          children: [
              Container(
                  width: 100, height: 100,
                  decoration: BoxDecoration(border: Border.all(color: Colors.grey), borderRadius: BorderRadius.circular(8)),
                  child: _imageUrl.isNotEmpty 
                      ? Image.network(_imageUrl, fit: BoxFit.cover) 
                      : const Icon(LucideIcons.image, size: 40, color: Colors.grey),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(onPressed: _pickAndUploadImage, icon: const Icon(LucideIcons.upload), label: const Text('Resim Yükle'))
          ],
      );
  }
}
