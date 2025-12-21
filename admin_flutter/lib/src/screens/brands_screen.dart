import 'dart:async';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/brand.dart';
import '../repositories/repositories.dart';
import '../widgets/widgets.dart';
import 'package:provider/provider.dart';
import '../services/image_upload_service.dart';

class BrandsScreen extends StatefulWidget {
  const BrandsScreen({super.key});

  @override
  State<BrandsScreen> createState() => _BrandsScreenState();
}

class _BrandsScreenState extends State<BrandsScreen> {
  final _brandRepo = BrandRepository();
  late ImageUploadService _imageService;
  
  List<Brand> _brands = [];
  bool _isLoading = true;
  
  // Search & Pagination
  Timer? _debounce;
  String _searchQuery = '';
  int _currentPage = 1;
  int _pageSize = 20;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final apiUrl = Provider.of<String>(context, listen: false);
    _imageService = ImageUploadService(apiBaseUrl: apiUrl);
  }

  @override
  void initState() {
    super.initState();
    _loadBrands();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadBrands() async {
    setState(() => _isLoading = true);
    try {
      final brands = await _brandRepo.getBrands(
        searchQuery: _searchQuery,
        page: _currentPage,
        pageSize: _pageSize,
      );
      setState(() {
        _brands = brands;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _onSearchChanged(String query) {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 500), () {
      setState(() {
        _searchQuery = query;
        _currentPage = 1;
      });
      _loadBrands();
    });
  }

  Future<void> _showBrandDialog([Brand? brand]) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: brand?.name);
    final descController = TextEditingController(text: brand?.description);
    String? logoUrl = brand?.logoUrl;
    bool isUploading = false;

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(brand == null ? 'Yeni Marka' : 'Markayı Düzenle'),
            content: SizedBox(
              width: 500,
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Logo Upload
                    GestureDetector(
                      onTap: () async {
                        final picker = ImagePicker();
                        final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                        
                        if (image != null) {
                          setDialogState(() => isUploading = true);
                          try {
                            final bytes = await image.readAsBytes();
                            final url = await _imageService.uploadImage(bytes, image.name);
                            
                            setDialogState(() {
                              logoUrl = url;
                              isUploading = false;
                            });
                          } catch (e) {
                            setDialogState(() => isUploading = false);
                            if (mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
                            }
                          }
                        }
                      },
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Theme.of(context).canvasColor,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Theme.of(context).dividerColor),
                        ),
                        child: isUploading
                            ? const Center(child: CircularProgressIndicator())
                            : logoUrl != null
                                ? ClipRRect(
                                    borderRadius: BorderRadius.circular(12),
                                    child: NetworkImageWrapper(imageUrl: logoUrl, fit: BoxFit.cover, borderRadius: 8),
                                  )
                                : const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(LucideIcons.image, size: 32, color: Colors.grey),
                                      SizedBox(height: 4),
                                      Text('Logo Seç', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                    ],
                                  ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Marka Adı',
                        hintText: 'Örn: Nike',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) => value?.isEmpty == true ? 'Zorunlu alan' : null,
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: descController,
                      decoration: const InputDecoration(
                        labelText: 'Açıklama',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                  ],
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
                      final data = {
                        'name': nameController.text,
                        'slug': nameController.text.toLowerCase().replaceAll(' ', '-'),
                        'description': descController.text,
                        'logo_url': logoUrl,
                        'updated_at': DateTime.now().toIso8601String(),
                      };

                      if (brand == null) {
                        await _brandRepo.create(data);
                      } else {
                        await _brandRepo.update(brand.id, data);
                      }

                      if (mounted) {
                        Navigator.pop(context);
                        _loadBrands();
                      }
                    } catch (e) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Hata: $e')),
                      );
                    }
                  }
                },
                child: Text(brand == null ? 'Oluştur' : 'Güncelle'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _deleteBrand(Brand brand) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Markayı Sil'),
        content: Text('${brand.name} markasını silmek istediğinize emin misiniz?'),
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
      await _brandRepo.delete(brand.id);
      _loadBrands();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Markalar', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Ürün markalarını yönetin', style: TextStyle(color: Colors.grey)),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _showBrandDialog(),
                  icon: const Icon(LucideIcons.plus, size: 18),
                  label: const Text('Yeni Marka'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Filters
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: const InputDecoration(
                        hintText: 'Marka ara...',
                        prefixIcon: Icon(LucideIcons.search),
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                      ),
                      onChanged: _onSearchChanged,
                    ),
                  ),
                  const SizedBox(width: 16),
                  DropdownButton<int>(
                    value: _pageSize,
                    underline: const SizedBox(),
                    items: [10, 20, 50, 100].map((e) => DropdownMenuItem(value: e, child: Text('$e Kayıt'))).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _pageSize = val;
                          _currentPage = 1;
                        });
                        _loadBrands();
                      }
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Table
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardTheme.color,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _brands.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(LucideIcons.tag, size: 48, color: Colors.grey[300]),
                                const SizedBox(height: 16),
                                Text('Marka bulunamadı', style: TextStyle(color: Colors.grey[600])),
                              ],
                            ),
                          )
                        : Column(
                            children: [
                              // Table Header
                              Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    const SizedBox(width: 60, child: Text('LOGO', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey))),
                                    const Expanded(flex: 3, child: Text('MARKA ADI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey))),
                                    const Expanded(flex: 4, child: Text('AÇIKLAMA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey))),
                                    const SizedBox(width: 100, child: Text('İŞLEMLER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey), textAlign: TextAlign.right)),
                                  ],
                                ),
                              ),
                              const Divider(height: 1),
                              // Table Body
                              Expanded(
                                child: ListView.separated(
                                  itemCount: _brands.length,
                                  separatorBuilder: (context, index) => const Divider(height: 1),
                                  itemBuilder: (context, index) {
                                    final brand = _brands[index];
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width: 60,
                                            height: 40,
                                            child: brand.logoUrl != null
                                                ? ClipRRect(
                                                    borderRadius: BorderRadius.circular(6),
                                                    child: NetworkImageWrapper(imageUrl: brand.logoUrl, fit: BoxFit.contain, borderRadius: 8),
                                                  )
                                                : const Center(child: Icon(LucideIcons.image, size: 20, color: Colors.grey)),
                                          ),
                                          Expanded(
                                            flex: 3,
                                            child: Padding(
                                              padding: const EdgeInsets.only(left: 12),
                                              child: Text(brand.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 4,
                                            child: Text(
                                              brand.description ?? '-',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(color: Colors.grey.shade600),
                                            ),
                                          ),
                                          SizedBox(
                                            width: 100,
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.end,
                                              children: [
                                                IconButton(
                                                  icon: const Icon(LucideIcons.edit2, size: 18),
                                                  onPressed: () => _showBrandDialog(brand),
                                                  tooltip: 'Düzenle',
                                                  padding: EdgeInsets.zero,
                                                  constraints: const BoxConstraints(),
                                                ),
                                                const SizedBox(width: 16),
                                                IconButton(
                                                  icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.red),
                                                  onPressed: () => _deleteBrand(brand),
                                                  tooltip: 'Sil',
                                                  padding: EdgeInsets.zero,
                                                  constraints: const BoxConstraints(),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
              ),
            ),
            
            // Pagination
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    onPressed: _currentPage > 1
                        ? () {
                            setState(() => _currentPage--);
                            _loadBrands();
                          }
                        : null,
                    icon: const Icon(LucideIcons.chevronLeft),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      border: Border.all(color: Theme.of(context).dividerColor),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text('Sayfa $_currentPage'),
                  ),
                  IconButton(
                    onPressed: _brands.length == _pageSize
                        ? () {
                            setState(() => _currentPage++);
                            _loadBrands();
                          }
                        : null,
                    icon: const Icon(LucideIcons.chevronRight),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
