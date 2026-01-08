import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/app_colors.dart'; 
import '../repositories/repositories.dart';
import '../models/models.dart';

// --- QUICK CATEGORY ADD SHEET ---

class QuickCategoryAddSheet extends StatefulWidget {
  final Function(Category) onSaved;

  const QuickCategoryAddSheet({super.key, required this.onSaved});

  @override
  State<QuickCategoryAddSheet> createState() => _QuickCategoryAddSheetState();
}

class _QuickCategoryAddSheetState extends State<QuickCategoryAddSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _categoryRepo = CategoryRepository();
  bool _isSaving = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSaving = true);
    try {
      final name = _nameController.text.trim();
      final slug = name.toLowerCase()
          .replaceAll(' ', '-')
          .replaceAll('ı', 'i')
          .replaceAll('ğ', 'g')
          .replaceAll('ü', 'u')
          .replaceAll('ş', 's')
          .replaceAll('ö', 'o')
          .replaceAll('ç', 'c')
          .replaceAll(RegExp(r'[^a-z0-9-]'), '');

      // Simple category creation without image first
      final category = Category(
        name: name,
        slug: slug,
        isActive: true,
        parentId: 0, // Root category default
        description: '', // Required by non-nullable field? Check model. Assuming optional or default. 
        // If required, provide empty string.
        createdAt: DateTime.now(),
        // other fields
      );

      await _categoryRepo.create(category);

      widget.onSaved(category);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Hızlı Kategori Ekle', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(LucideIcons.x)),
            ],
          ),
          const Divider(),
          const SizedBox(height: 16),
          Expanded(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Kategori Adı',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v?.isEmpty == true ? 'Gerekli' : null,
                  ),
                  const SizedBox(height: 16),
                  const Text('Daha fazla detay (resim vb.) için ana kategori sayfasını kullanın.', style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isSaving 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                  : const Text('Kategori Oluştur'),
            ),
          ),
        ],
      ),
    );
  }
}

// --- QUICK BRAND ADD SHEET ---

class QuickBrandAddSheet extends StatefulWidget {
  final Function(Brand) onSaved;

  const QuickBrandAddSheet({super.key, required this.onSaved});

  @override
  State<QuickBrandAddSheet> createState() => _QuickBrandAddSheetState();
}

class _QuickBrandAddSheetState extends State<QuickBrandAddSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _brandRepo = BrandRepository();
  bool _isSaving = false;

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isSaving = true);
    try {
      final name = _nameController.text.trim();
      final slug = name.toLowerCase()
          .replaceAll(' ', '-')
          .replaceAll('ı', 'i')
          .replaceAll('ğ', 'g')
          .replaceAll('ü', 'u')
          .replaceAll('ş', 's')
          .replaceAll('ö', 'o')
          .replaceAll('ç', 'c')
          .replaceAll(RegExp(r'[^a-z0-9-]'), '');

      // Simple brand creation without image first
      final brand = Brand(
        name: name,
        slug: slug,
        isActive: true, // Check if Brand has isActive
        createdAt: DateTime.now(),
      );

      await _brandRepo.create(brand);

      widget.onSaved(brand);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Hızlı Marka Ekle', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(LucideIcons.x)),
            ],
          ),
          const Divider(),
          const SizedBox(height: 16),
          Expanded(
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Marka Adı',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) => v?.isEmpty == true ? 'Gerekli' : null,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _save,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: _isSaving 
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)) 
                  : const Text('Marka Oluştur'),
            ),
          ),
        ],
      ),
    );
  }
}
