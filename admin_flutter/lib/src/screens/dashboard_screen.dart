import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../theme/theme_provider.dart';
import '../repositories/repositories.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import '../widgets/admin_layout.dart';
import '../widgets/modern_card.dart';
import '../widgets/stat_card_v2.dart';
// Import other screens
import 'orders_screen.dart';
import 'analytics_screen.dart';
import 'attribute_list_screen.dart';
import 'products_screen.dart';
import 'customers_screen.dart';
import 'settings_screen.dart';
import 'messages_screen.dart';
import 'cms/pages_screen.dart';
import 'cms/blog_screen.dart';
import 'reviews_screen.dart';
import 'brands_screen.dart';
import 'categories_screen.dart';
import 'stock_screen.dart';
import 'create_order_screen.dart';
import 'product_detail_screen.dart';
import 'stock_requests_screen.dart';
import 'coming_soon_screen.dart';
import 'users_screen.dart';
import 'notifications_screen.dart';
import 'coupons_screen.dart';
import 'promotions_screen.dart';
import 'payment_settings_screen.dart';
import 'shipping_settings_screen.dart';
import 'stores_screen.dart';
import 'branding_screen.dart';

class DashboardScreen extends StatefulWidget {
  final int initialIndex;
  const DashboardScreen({super.key, this.initialIndex = 0});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late int _selectedIndex;

  // Repositories
  final _orderRepo = OrderRepository();
  final _productRepo = ProductRepository();
  final _customerRepo = CustomerRepository();
  
  // Stats
  double _totalRevenue = 0;
  int _activeOrders = 0;
  int _lowStockCount = 0;
  int _customerCount = 0;
  List<Order> _recentOrders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final storeId = userProvider.assignedStoreId;
      
      final revenue = await _orderRepo.getTotalRevenue(storeId: storeId);
      final activeOrders = await _orderRepo.getActiveCount(storeId: storeId);
      final lowStock = await _productRepo.getLowStock(storeId: storeId);
      final customerCount = await _customerRepo.getCount(storeId: storeId);
      final recentOrders = await _orderRepo.getRecent(limit: 5, storeId: storeId);

      if (mounted) {
        setState(() {
          _totalRevenue = revenue;
          _activeOrders = activeOrders;
          _lowStockCount = lowStock.length;
          _customerCount = customerCount;
          _recentOrders = recentOrders;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Dashboard Load Error: $e');
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatCurrency(double value) {
    return '₺${value.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    )}';
  }

  String _getTitle() {
     // Simplified for brevity, same switch case logic
    switch (_selectedIndex) {
      case 0: return 'Genel Bakış';
      case 1: return 'Analitik';
      case 2: return 'Ürün Yönetimi';
      case 3: return 'Özellikler & Varyantlar';
      case 4: return 'Siparişler';
      case 5: return 'Müşteriler';
      case 6: return 'Mağaza Ayarları';
      case 7: return 'Kullanıcılar';
      case 9: return 'Mesajlar';
      case 19: return 'Sayfalar';
      case 20: return 'Blog Yazıları';
      default: return 'Panel';
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminLayout(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) => setState(() => _selectedIndex = index),
      title: _getTitle(),
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    // Same switch case for screen routing
     switch (_selectedIndex) {
      case 0: return _buildDashboardOverview();
      case 1: return const AnalyticsScreen();
      case 2: return OrdersScreen();
      case 3: return ProductsScreen();
      case 4: return CustomersScreen();
      case 5: return const StockScreen();
      case 6: return SettingsScreen();
      case 7: return UsersScreen();
      case 8: return const NotificationsScreen(); 
      case 9: return MessagesScreen();
      case 10: return const BrandsScreen();
      case 11: return const CategoriesScreen();
      case 12: return const PaymentSettingsScreen();
      case 13: return const CouponsScreen();
      case 14: return const ShippingSettingsScreen();
      case 15: return const ReviewsScreen();
      case 16: return const PromotionsScreen();
      case 17: return const StoresScreen();
      case 18: return const StockRequestsScreen();
      case 19: return const PagesScreen();
      case 20: return const BlogScreen();
      case 21: return const AttributeListScreen();
      case 22: return const BrandingScreen();
      default: return const Center(child: Text('Sayfa bulunamadı'));
    }
  }

  // V2 Dashboard Overview
  Widget _buildDashboardOverview() {
     final user = Supabase.instance.client.auth.currentUser;
    final userName = user?.userMetadata?['first_name'] ?? 'Yönetici';

    if (_isLoading) return const Center(child: CircularProgressIndicator());

    return Container(
      color: AppColors.slate50, // V2 Background
      child: RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header V2
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                   Column(
                     crossAxisAlignment: CrossAxisAlignment.start,
                     children: [
                       Text('Merhaba, $userName 👋', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.slate900)),
                       const SizedBox(height: 4),
                       Text('Bugünkü mağaza durumun özeti burada.', style: const TextStyle(color: AppColors.slate500)),
                     ],
                   ),
                   ModernCard(
                     padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                     child: Row(
                       children: [
                         const Icon(LucideIcons.calendar, size: 16, color: AppColors.slate500),
                         const SizedBox(width: 8),
                         Text(
                           DateTime.now().toString().split(' ')[0], 
                           style: const TextStyle(fontWeight: FontWeight.w600, color: AppColors.slate700)
                        ),
                       ],
                     ),
                   ),
                ],
              ),
              const SizedBox(height: 32),

              // Stats Grid
              LayoutBuilder(builder: (context, constraints) {
                final width = constraints.maxWidth;
                int cols = width > 1200 ? 4 : (width > 800 ? 2 : 1);
                double gap = 24.0;
                double itemWidth = (width - ((cols - 1) * gap)) / cols;

                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    SizedBox(width: itemWidth, child: StatCardV2(
                      title: 'TOPLAM SATIŞ',
                      value: _formatCurrency(_totalRevenue),
                      trend: '+12.5%',
                      isTrendUp: true,
                      icon: LucideIcons.barChart3, // Flowkit uses bar chart icon
                      iconColor: AppColors.emerald,
                    )),
                    SizedBox(width: itemWidth, child: StatCardV2(
                      title: 'AKTİF SİPARİŞLER',
                      value: '$_activeOrders',
                      trend: '+4',
                      isTrendUp: true,
                      icon: LucideIcons.shoppingBag,
                      iconColor: AppColors.violet,
                    )),
                    SizedBox(width: itemWidth, child: StatCardV2(
                      title: 'TOPLAM MÜŞTERİ',
                      value: '$_customerCount',
                      trend: '+2.1%',
                      isTrendUp: true,
                      icon: LucideIcons.users,
                      iconColor: AppColors.blue,
                    )),
                     SizedBox(width: itemWidth, child: StatCardV2(
                      title: 'DÜŞÜK STOK',
                      value: '$_lowStockCount',
                      trend: _lowStockCount > 0 ? 'Uyarı' : 'Normal',
                      isTrendUp: _lowStockCount == 0,
                      icon: LucideIcons.alertTriangle,
                      iconColor: _lowStockCount > 0 ? AppColors.amber : AppColors.success,
                    )),
                  ],
                );
              }),
              const SizedBox(height: 32),

              // Bottom Section: Recent Orders & Quick Actions
              LayoutBuilder(builder: (context, constraints) {
                 if (constraints.maxWidth < 1000) {
                   return Column(
                     children: [
                       _buildQuickActions(),
                       const SizedBox(height: 24),
                       _buildRecentOrders(),
                     ],
                   );
                 }
                 return Row(
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Expanded(flex: 2, child: _buildRecentOrders()),
                     const SizedBox(width: 24),
                     Expanded(flex: 1, child: _buildQuickActions()),
                   ],
                 );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecentOrders() {
    return ModernCard(
      header: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('Son Siparişler', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          TextButton(onPressed: () => setState(() => _selectedIndex = 2), child: const Text('Tümünü Gör')),
        ],
      ),
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          if (_recentOrders.isEmpty)
            const Padding(padding: EdgeInsets.all(32), child: Center(child: Text('Sipariş bulunamadı.')))
          else
            ...List.generate(_recentOrders.length, (index) {
              final order = _recentOrders[index];
              return Container(
                decoration: const BoxDecoration(
                  border: Border(bottom: BorderSide(color: AppColors.slate100)),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.slate100,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(LucideIcons.package, size: 20, color: AppColors.slate600),
                  ),
                  title: Text(order.customerName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                  subtitle: Text('#${order.orderNumber}', style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text('₺${order.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      const SizedBox(height: 4),
                       Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: _getStatusColor(order.status).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          order.statusLabel,
                          style: TextStyle(color: _getStatusColor(order.status), fontSize: 10, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    return ModernCard(
      header: const Text('Hızlı İşlemler', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      child: Column(
        children: [
          _buildActionItem('Yeni Sipariş', LucideIcons.plusCircle, () {
             Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateOrderScreen()));
          }),
          const Divider(height: 1, color: AppColors.slate100),
          _buildActionItem('Ürün Ekle', LucideIcons.packagePlus, () {
             Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(onBack: () => Navigator.pop(context))));
          }),
          const Divider(height: 1, color: AppColors.slate100),
          _buildActionItem('Stok Güncelle', LucideIcons.refreshCw, () => setState(() => _selectedIndex = 5)),
          const Divider(height: 1, color: AppColors.slate100),
          _buildActionItem('Kampanya Oluştur', LucideIcons.ticket, () => setState(() => _selectedIndex = 16)),
        ],
      ),
    );
  }

  Widget _buildActionItem(String title, IconData icon, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.slate500),
            const SizedBox(width: 12),
            Text(title, style: const TextStyle(fontWeight: FontWeight.w500, color: AppColors.slate700)),
            const Spacer(),
            const Icon(LucideIcons.chevronRight, size: 16, color: AppColors.slate300),
          ],
        ),
      ),
    );
  }
  
  Color _getStatusColor(String status) {
      switch (status) {
        case 'pending': return Colors.amber;
        case 'confirmed': return Colors.blue;
        case 'processing': return Colors.orange;
        case 'shipped': return Colors.indigo;
        case 'delivered': return Colors.teal;
        case 'completed': return Colors.green;
        case 'cancelled': return Colors.red;
        default: return Colors.grey;
      }
  }
}
