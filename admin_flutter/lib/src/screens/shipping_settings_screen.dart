import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/shipping_company.dart';
import '../repositories/shipping_repository.dart';
import '../theme/theme_provider.dart';

class ShippingSettingsScreen extends StatefulWidget {
  const ShippingSettingsScreen({super.key});

  @override
  State<ShippingSettingsScreen> createState() => _ShippingSettingsScreenState();
}

class _ShippingSettingsScreenState extends State<ShippingSettingsScreen> {
  final _shippingRepo = ShippingRepository();
  List<ShippingCompany> _companies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCompanies();
  }

  Future<void> _loadCompanies() async {
    try {
      // Use onlyActive = false to see all companies and toggle them
      final companies = await _shippingRepo.getCompanies(onlyActive: false);
      if (mounted) {
        setState(() {
          _companies = companies;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _toggleActive(ShippingCompany company) async {
    // Optimistic
    final newStatus = !company.isActive;
    setState(() {
       final index = _companies.indexWhere((c) => c.id == company.id);
       if (index != -1) {
         _companies[index] = company.copyWith(isActive: newStatus);
       }
    });

    try {
      await _shippingRepo.updateCompany(company.id, isActive: newStatus);
    } catch (e) {
      // Revert on error
      if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
           _loadCompanies();
      }
    }
  }

  Future<void> _editCompany(ShippingCompany company) async {
    final nameCtrl = TextEditingController(text: company.name);
    final urlCtrl = TextEditingController(text: company.trackingUrlPattern ?? '');

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${company.name} Düzenle'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Firma Adı', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: urlCtrl,
              decoration: const InputDecoration(
                labelText: 'Takip URL Şablonu', 
                hintText: 'https://kargo.com/track?id=',
                border: OutlineInputBorder(),
                helperText: 'Kargo takip no sonuna eklenecek',
                helperMaxLines: 2,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );

    if (result == true) {
      try {
        await _shippingRepo.updateCompany(
          company.id, 
          name: nameCtrl.text, 
          trackingUrlPattern: urlCtrl.text.isEmpty ? null : urlCtrl.text
        );
        _loadCompanies();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    }
  }
  
  Future<void> _addNewCompany() async {
     final nameCtrl = TextEditingController();
    final urlCtrl = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yeni Kargo Firması'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: 'Firma Adı', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: urlCtrl,
              decoration: const InputDecoration(
                labelText: 'Takip URL Şablonu', 
                hintText: 'https://kargo.com/track?id=',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
            child: const Text('Ekle'),
          ),
        ],
      ),
    );

    if (result == true) {
      try {
        await _shippingRepo.addCompany(nameCtrl.text, urlCtrl.text.isEmpty ? null : urlCtrl.text);
        _loadCompanies();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    }
  }


  Future<void> _deleteCompany(ShippingCompany company) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Firmayı Sil'),
        content: Text('${company.name} firmasını silmek istediğinize emin misiniz?'),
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
      try {
        await _shippingRepo.deleteCompany(company.id);
        _loadCompanies();
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
           // Header - Clean White
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(bottom: BorderSide(color: AppColors.lightBorder)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('AYARLAR',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blue.shade400)),
                    const Text('Kargo Yönetimi', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: _addNewCompany,
                  icon: const Icon(LucideIcons.plus, size: 18),
                  label: const Text('Yeni Firma'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ],
            ),
          ),

          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ListView.separated(
                    padding: const EdgeInsets.all(24),
                    itemCount: _companies.length,
                    separatorBuilder: (c, i) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final company = _companies[index];
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.lightBorder),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.02),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                               padding: const EdgeInsets.all(10),
                               decoration: BoxDecoration(
                                 color: AppColors.primary.withOpacity(0.1),
                                 borderRadius: BorderRadius.circular(8),
                               ),
                               child: Icon(LucideIcons.truck, color: AppColors.primary, size: 24),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(company.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                  if (company.trackingUrlPattern != null)
                                    Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Text(
                                        company.trackingUrlPattern!,
                                        style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(LucideIcons.edit2, size: 18, color: Colors.grey),
                              onPressed: () => _editCompany(company),
                              tooltip: 'Düzenle',
                            ),
                            IconButton(
                               icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.red),
                               onPressed: () => _deleteCompany(company),
                               tooltip: 'Sil',
                            ),
                            const SizedBox(width: 8),
                            Switch(
                              value: company.isActive,
                              onChanged: (_) => _toggleActive(company),
                              activeColor: AppColors.primary,
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
