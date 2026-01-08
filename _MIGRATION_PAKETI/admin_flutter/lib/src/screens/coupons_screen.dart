import '../widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/coupon.dart';
import '../repositories/coupon_repository.dart';
import '../theme/theme_provider.dart';
import 'coupon_detail_screen.dart';

class CouponsScreen extends StatefulWidget {
  const CouponsScreen({super.key});

  @override
  State<CouponsScreen> createState() => _CouponsScreenState();
}

class _CouponsScreenState extends State<CouponsScreen> {
  final _couponRepo = CouponRepository();
  List<Coupon> _coupons = [];
  bool _isLoading = true;

  // SPA State
  Coupon? _selectedCoupon;
  bool _isCreating = false;

  @override
  void initState() {
    super.initState();
    _loadCoupons();
  }

  Future<void> _loadCoupons() async {
    try {
      final coupons = await _couponRepo.getCoupons();
      if (mounted) {
        setState(() {
          _coupons = coupons;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
        setState(() => _isLoading = false);
      }
    }
  }

  void _handleBack() {
    setState(() {
      _selectedCoupon = null;
      _isCreating = false;
    });
    _loadCoupons(); // Reload to reflect changes
  }

  void _handleDelete(Coupon coupon) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kuponu Sil?'),
        content: Text('${coupon.code} kuponunu silmek istediğinize emin misiniz?'),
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

    if (confirm == true) {
      await _couponRepo.deleteCoupon(coupon.id);
      _loadCoupons();
    }
  }

  @override
  Widget build(BuildContext context) {
    // 1. Show Detail/Create View if active
    if (_isCreating || _selectedCoupon != null) {
      return CouponDetailScreen(
        coupon: _selectedCoupon,
        onBack: _handleBack,
      );
    }

    // 2. Show List View
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Header
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('PAZARLAMA',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 0.5)),
                    const Text('Kuponlar', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () => setState(() => _isCreating = true),
                  icon: const Icon(LucideIcons.plus, size: 18),
                  label: const Text('Yeni Kupon'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ),

          // 2. List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _coupons.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(LucideIcons.ticket, size: 64, color: AppColors.slate300),
                            const SizedBox(height: 16),
                            const Text('Henüz kupon yok', style: TextStyle(color: AppColors.slate500)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                        itemCount: _coupons.length,
                        itemBuilder: (context, index) {
                          final coupon = _coupons[index];
                          final isActive = coupon.isActive;
                          
                          return AdminListTile(
                            onTap: () => setState(() => _selectedCoupon = coupon),
                            
                            leading: Container(
                              width: 48, height: 48,
                              decoration: BoxDecoration(
                                color: isActive ? Colors.green.withOpacity(0.1) : AppColors.slate100,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(
                                LucideIcons.ticket,
                                color: isActive ? Colors.green : AppColors.slate400,
                              ),
                            ),
                            
                            title: Text(coupon.code, style: const TextStyle(fontWeight: FontWeight.bold)),
                            
                            subtitle: Text(
                              '${coupon.discountType == 'percentage' ? '%' : '₺'}${coupon.discountValue} İndirim • ${coupon.usageCount} kez kullanıldı',
                              style: const TextStyle(fontSize: 12, color: AppColors.slate500),
                            ),
                            
                            statusBadge: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: isActive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: isActive ? Colors.green.withOpacity(0.2) : Colors.red.withOpacity(0.2)),
                              ),
                              child: Text(
                                isActive ? 'Aktif' : 'Pasif',
                                style: TextStyle(
                                  color: isActive ? Colors.green : Colors.red,
                                  fontSize: 11, fontWeight: FontWeight.bold
                                ),
                              ),
                            ),
                            
                            actions: [
                               IconButton(
                                icon: const Icon(LucideIcons.pencil, size: 18, color: AppColors.primary),
                                onPressed: () => setState(() => _selectedCoupon = coupon),
                                tooltip: 'Düzenle',
                              ),
                              IconButton(
                                icon: Icon(LucideIcons.trash2, size: 18, color: Colors.red.shade400),
                                onPressed: () => _handleDelete(coupon),
                                tooltip: 'Sil',
                              ),
                            ],
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
