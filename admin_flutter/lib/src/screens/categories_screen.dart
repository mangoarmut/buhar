import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/category.dart';
import '../repositories/repositories.dart';
import '../widgets/widgets.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../services/image_upload_service.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  final _categoryRepo = CategoryRepository();
  late ImageUploadService _imageService;
  
  List<Category> _categories = [];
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
    _loadCategories();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  Future<void> _loadCategories() async {
    setState(() => _isLoading = true);
    try {
      final categories = await _categoryRepo.getCategories(
        searchQuery: _searchQuery,
        page: _currentPage,
        pageSize: _pageSize,
      );
      setState(() {
        _categories = categories;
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
      _loadCategories();
    });
  }

  Future<void> _showCategoryDialog([Category? category]) async {
    final formKey = GlobalKey<FormState>();
    final nameController = TextEditingController(text: category?.name);
    final descController = TextEditingController(text: category?.description);
    String? imageUrl = category?.imageUrl;
    // Roles
    List<String> selectedRoles = category?.allowedRoles ?? [];
    final availableRoles = {
      'store_admin': 'Mağaza Yöneticisi',
      'dealer': 'Bayi',
      'authenticated': 'Kayıtlı Üye',
      'guest': 'Ziyaretçi',
    };
    
    bool isUploading = false;

    await showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(category == null ? 'Yeni Kategori' : 'Kategoriyi Düzenle'),
          content: SizedBox(
            width: 500,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image Upload
                    Center(
                      child: GestureDetector(
                        onTap: () async {
                          final picker = ImagePicker();
                          final XFile? image = await picker.pickImage(source: ImageSource.gallery);
                          
                          if (image != null) {
                            setDialogState(() => isUploading = true);
                            try {
                              final bytes = await image.readAsBytes();
                              final url = await _imageService.uploadImage(bytes, image.name);
                              
                              setDialogState(() {
                                imageUrl = url;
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
                              : imageUrl != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(12),
                                      child: NetworkImageWrapper(imageUrl: imageUrl, fit: BoxFit.cover, borderRadius: 8),
                                    )
                                  : const Column(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(LucideIcons.image, size: 32, color: Colors.grey),
                                        SizedBox(height: 4),
                                        Text('Görsel Seç', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                      ],
                                    ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    TextFormField(
                      controller: nameController,
                      decoration: const InputDecoration(
                        labelText: 'Kategori Adı',
                        hintText: 'Örn: Elektronik',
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
                    const SizedBox(height: 16),
                    
                    const Text('Erişim Yetkisi (Boş = Herkes)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: availableRoles.entries.map((e) {
                        final isSelected = selectedRoles.contains(e.key);
                        return FilterChip(
                          label: Text(e.value),
                          selected: isSelected,
                          onSelected: (val) {
                            setDialogState(() {
                              if (val) {
                                selectedRoles.add(e.key);
                              } else {
                                selectedRoles.remove(e.key);
                              }
                            });
                          },
                        );
                      }).toList(),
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
                    final data = {
                      'name': nameController.text,
                      'slug': nameController.text.toLowerCase().replaceAll(' ', '-'),
                      'description': descController.text,
                      'image_url': imageUrl,
                      'updated_at': DateTime.now().toIso8601String(),
                      'allowed_roles': selectedRoles.isEmpty ? null : selectedRoles,
                    };

                    if (category == null) {
                      await _categoryRepo.create(data);
                    } else {
                      await _categoryRepo.update(category.id, data);
                    }

                    if (mounted) {
                      Navigator.pop(context);
                      _loadCategories();
                    }
                  } catch (e) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Hata: $e')),
                    );
                  }
                }
              },
              child: Text(category == null ? 'Oluştur' : 'Güncelle'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _deleteCategory(Category category) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kategoriyi Sil'),
        content: Text('${category.name} kategorisini silmek istediğinize emin misiniz?'),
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
      await _categoryRepo.delete(category.id);
      _loadCategories();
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
                    Text('Kategoriler', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    SizedBox(height: 4),
                    Text('Ürün kategorilerini yönetin', style: TextStyle(color: Colors.grey)),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => _showCategoryDialog(),
                  icon: const Icon(LucideIcons.plus, size: 18),
                  label: const Text('Yeni Kategori'),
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
                        hintText: 'Kategori ara...',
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
                        _loadCategories();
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
                    : _categories.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(LucideIcons.layers, size: 48, color: Colors.grey[300]),
                                const SizedBox(height: 16),
                                Text('Kategori bulunamadı', style: TextStyle(color: Colors.grey[600])),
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
                                    const Expanded(flex: 3, child: Text('KATEGORİ ADI', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey))),
                                    const Expanded(flex: 4, child: Text('AÇIKLAMA', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey))),
                                    const SizedBox(width: 100, child: Text('İŞLEMLER', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey), textAlign: TextAlign.right)),
                                  ],
                                ),
                              ),
                              const Divider(height: 1),
                              // Table Body
                              Expanded(
                                child: ListView.separated(
                                  itemCount: _categories.length,
                                  separatorBuilder: (context, index) => const Divider(height: 1),
                                  itemBuilder: (context, index) {
                                    final category = _categories[index];
                                    return Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                      child: Row(
                                        children: [
                                          // Column 1: Image + Name (Flex 3)
                                          Expanded(
                                            flex: 3,
                                            child: Row(
                                              children: [
                                                SizedBox(
                                                  width: 48,
                                                  height: 48,
                                                  child: category.imageUrl != null
                                                      ? ClipRRect(
                                                          borderRadius: BorderRadius.circular(6),
                                                          child: NetworkImageWrapper(imageUrl: category.imageUrl, fit: BoxFit.cover, borderRadius: 8),
                                                        )
                                                      : Container(
                                                          decoration: BoxDecoration(
                                                            color: Colors.orange.shade50,
                                                            borderRadius: BorderRadius.circular(6),
                                                          ),
                                                          child: Icon(LucideIcons.folder, size: 20, color: Colors.orange.shade700),
                                                        ),
                                                ),
                                                const SizedBox(width: 12),
                                                Expanded(
                                                  child: Text(
                                                    category.name, 
                                                    style: const TextStyle(fontWeight: FontWeight.w500),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          
                                          // Column 2: Description (Flex 4)
                                          Expanded(
                                            flex: 4,
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(horizontal: 8),
                                              child: Text(
                                                category.description ?? '-',
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(color: Colors.grey.shade600),
                                              ),
                                            ),
                                          ),

                                          // Column 3: Actions (Fixed 100)
                                          SizedBox(
                                            width: 100,
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.end,
                                              children: [
                                                IconButton(
                                                  icon: const Icon(LucideIcons.edit2, size: 18),
                                                  onPressed: () => _showCategoryDialog(category),
                                                  tooltip: 'Düzenle',
                                                  padding: EdgeInsets.zero,
                                                  constraints: const BoxConstraints(),
                                                ),
                                                const SizedBox(width: 16),
                                                IconButton(
                                                  icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.red),
                                                  onPressed: () => _deleteCategory(category),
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
                            _loadCategories();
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
                    onPressed: _categories.length == _pageSize
                        ? () {
                            setState(() => _currentPage++);
                            _loadCategories();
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
