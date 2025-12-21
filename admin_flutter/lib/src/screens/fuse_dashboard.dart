import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/widgets.dart';
import '../widgets/fuse_header.dart';
import '../repositories/repositories.dart';
import '../models/models.dart';
import '../theme/theme_provider.dart';
import 'orders_screen.dart';
import 'products_screen.dart';
import 'customers_screen.dart';
import 'users_screen.dart';
import 'stock_screen.dart';
import 'settings_screen.dart';
import 'analytics_screen.dart';
import 'messages_screen.dart';
import 'notifications_screen.dart';
import 'brands_screen.dart';
import 'categories_screen.dart';
import 'payment_settings_screen.dart';
import 'coupons_screen.dart';
import 'shipping_settings_screen.dart';
import 'reviews_screen.dart';
import 'promotions_screen.dart';
import 'create_order_screen.dart';
import 'stores_screen.dart';
import 'stock_requests_screen.dart';

class FuseDashboard extends StatefulWidget {
  const FuseDashboard({super.key});

  @override
  State<FuseDashboard> createState() => _FuseDashboardState();
}

class _FuseDashboardState extends State<FuseDashboard> {
  int _selectedIndex = 0;
  
  // Repositories
  final _orderRepo = OrderRepository();
  final _productRepo = ProductRepository();
  final _customerRepo = CustomerRepository();
  final _promoRepo = PromotionRepository();
  final _reviewRepo = ReviewRepository();
  
  // Stats
  double _totalRevenue = 0;
  int _activeOrders = 0;
  int _lowStockCount = 0;
  int _customerCount = 0;
  int _activePromosCount = 0;
  int _pendingReviewsCount = 0;
  List<Order> _recentOrders = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final revenue = await _orderRepo.getTotalRevenue();
      final activeOrders = await _orderRepo.getActiveCount();
      final lowStock = await _productRepo.getLowStock();
      final customerCount = await _customerRepo.getCount();
      final recentOrders = await _orderRepo.getRecent(limit: 5);
      
      // New Stats
      final promos = await _promoRepo.getPromotions();
      final activePromos = promos.where((p) => p.isActive).length;
      
      final pendingReviews = await _reviewRepo.getCount(status: 'pending');

      if (mounted) {
        setState(() {
          _totalRevenue = revenue;
          _activeOrders = activeOrders;
          _lowStockCount = lowStock.length;
          _customerCount = customerCount;
          _recentOrders = recentOrders;
          _activePromosCount = activePromos;
          _pendingReviewsCount = pendingReviews;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _handleLogout() async {
    await Supabase.instance.client.auth.signOut();
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  String _formatCurrency(double value) {
    if (value >= 1000) {
      return '${(value / 1000).toStringAsFixed(1)}K';
    }
    return value.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;
    final userName = user?.userMetadata?['first_name'] ?? 'Admin';

    return LayoutBuilder(
      builder: (context, constraints) {
        final isDesktop = constraints.maxWidth >= 900;

        if (isDesktop) {
          // Desktop Layout: Permanent Sidebar
          return Scaffold(
            body: Row(
              children: [
                FuseSidebar(
                  selectedIndex: _selectedIndex,
                  onItemSelected: (index) => setState(() => _selectedIndex = index),
                  onLogout: _handleLogout,
                ),
                Expanded(
                  child: Column(
                    children: [
                      // Global Header
                      FuseHeader(
                        title: _getPageTitle(_selectedIndex),
                        subtitle: _getPageSubtitle(_selectedIndex),
                        userInitials: userName.isNotEmpty ? userName.substring(0, 1).toUpperCase() : 'A',
                        isDarkMode: Provider.of<ThemeProvider>(context).isDarkMode,
                        onMessageTap: () => setState(() => _selectedIndex = 9),
                        onNotificationTap: () => setState(() => _selectedIndex = 8),
                        onSettingsTap: () => setState(() => _selectedIndex = 6),
                        onThemeTap: () => Provider.of<ThemeProvider>(context, listen: false).toggleTheme(),
                      ),
                      // Content Area
                      Expanded(
                        child: SelectionArea(child: _buildContent(userName)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        } else {
          // Mobile Layout: Drawer + AppBar
          return Scaffold(
            appBar: AppBar(
              backgroundColor: Theme.of(context).scaffoldBackgroundColor,
              elevation: 0,
              iconTheme: IconThemeData(color: AppColors.primary),
              title: Text(
                'HLW Admin',
                style: TextStyle(
                  color: Theme.of(context).textTheme.bodyLarge?.color,
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
              centerTitle: true,
            ),
            drawer: Drawer(
              width: 280,
              backgroundColor: AppColors.darkSidebar,
              child: FuseSidebar(
                selectedIndex: _selectedIndex,
                onItemSelected: (index) {
                  setState(() => _selectedIndex = index);
                  Navigator.pop(context); // Close drawer on selection
                },
                onLogout: _handleLogout,
              ),
            ),
            body: SelectionArea(child: _buildContent(userName)),
          );
        }
      },
    );
  }

  Widget _buildContent(String userName) {
    // Route based on selected index
    switch (_selectedIndex) {
      case 1: // Analitik
        return const AnalyticsScreen();
      case 2: // Siparişler
        return const OrdersScreen();
      case 3: // Ürünler
        return const ProductsScreen();
      case 10: // Markalar
        return const BrandsScreen();
      case 11: // Kategoriler
        return const CategoriesScreen();
      case 4: // Müşteriler
        return const CustomersScreen();
      case 5: // Stok
        return const StockScreen();
      case 6: // Mağaza Ayarları
        return const SettingsScreen();
      case 12: // Ödeme Ayarları
        return const PaymentSettingsScreen();
      case 13: // Kuponlar
        return const CouponsScreen();
      case 14: // Kargo Ayarları
        return const ShippingSettingsScreen();
      case 15: // Değerlendirmeler
        return const ReviewsScreen();
      case 16: // Kampanyalar
        return const PromotionsScreen();
      case 17: // Mağazalar (Super Admin)
        return const StoresScreen();
      case 18: // Stok Talepleri (Admin)
        return const StockRequestsScreen();
      case 7: // Kullanıcılar
        return const UsersScreen();
      case 8: // Bildirimler
        return const NotificationsScreen();
      case 9: // Mesajlar
        return const MessagesScreen();
      case 0: // Dashboard
      default:
        return _buildDashboardContent(userName);
    }
  }

  Widget _buildDashboardContent(String userName) {
    return _isLoading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _loadDashboardData,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Welcome Header
                  _buildWelcomeHeader(userName),
                  const SizedBox(height: 32),

                  // Stat Cards Row
                  _buildStatCardsGrid(),
                  const SizedBox(height: 32),

                  // Quick Actions & Recent Orders
                  LayoutBuilder(
                    builder: (context, constraints) {
                      if (constraints.maxWidth < 900) {
                        return Column(
                          children: [
                            _buildQuickActions(),
                            const SizedBox(height: 24),
                            _buildRecentOrdersCard(),
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 1,
                            child: _buildQuickActions(),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            flex: 2,
                            child: _buildRecentOrdersCard(),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
          );
  }

  Widget _buildWelcomeHeader(String userName) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isSmallScreen = constraints.maxWidth < 800;
        
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hoşgeldin, $userName! 👋',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).textTheme.bodyLarge?.color,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '${_activeOrders} aktif sipariş ve ${_recentOrders.length} yeni güncelleme var',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 15,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 24),
                      // Restore Buttons
                      Row(
                        children: [
                          _buildHeaderButton(
                            'Mesajlar', 
                            LucideIcons.messageSquare, 
                            Colors.blue,
                            () => setState(() => _selectedIndex = 9),
                          ),
                          const SizedBox(width: 12),
                          _buildHeaderButton(
                            'Ayarlar', 
                            LucideIcons.settings, 
                            Colors.green,
                            () => setState(() => _selectedIndex = 6),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                  // RealTimeHeader removed (moved to Global Header)

              ],
            ),
            if (isSmallScreen) ...[
              const SizedBox(height: 24),
              // Mobile specific header elements if needed
            ],
          ],
        );
      },
    );
  }

  Widget _buildHeaderButton(String label, IconData icon, Color color, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
      ),
    );
  }



  Widget _buildStatCardsGrid() {
    return LayoutBuilder(
      builder: (context, constraints) {
        // Responsive grid logic
        int crossAxisCount;
        if (constraints.maxWidth < 600) {
          crossAxisCount = 1; // Mobile
        } else if (constraints.maxWidth < 1300) {
          crossAxisCount = 2; // Tablet
        } else {
          crossAxisCount = 3; // Desktop (3 columns x 2 rows)
        }

        final gap = 24.0;
        final totalGap = gap * (crossAxisCount - 1);
        final cardWidth = (constraints.maxWidth - totalGap) / crossAxisCount;

        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            SizedBox(
              width: cardWidth,
              height: 160,
              child: FuseStatCard(
                title: 'Toplam Satış',
                value: _formatCurrency(_totalRevenue),
                subtitle: 'Tüm zamanlar',
                icon: LucideIcons.trendingUp,
                color: AppColors.primary, // Use Primary
                menuItems: [
                  const PopupMenuItem(value: 'export', child: Text('Dışa Aktar')),
                  const PopupMenuItem(value: 'details', child: Text('Detaylar')),
                ],
              ),
            ),
            SizedBox(
              width: cardWidth,
              height: 160,
              child: FuseStatCard(
                title: 'Aktif Siparişler',
                value: '$_activeOrders',
                subtitle: 'İşlem bekliyor',
                icon: LucideIcons.shoppingCart,
                color: Colors.blue, // Keep distinct colors for identification
                onTap: () => setState(() => _selectedIndex = 2),
              ),
            ),
            SizedBox(
              width: cardWidth,
              height: 160,
              child: FuseStatCard(
                title: 'Kritik Stok',
                value: '$_lowStockCount',
                subtitle: _lowStockCount > 0 ? 'Dikkat gerekiyor' : 'Stok yeterli',
                icon: LucideIcons.alertTriangle,
                color: _lowStockCount > 0 ? AppColors.error : AppColors.success,
                onTap: () => setState(() => _selectedIndex = 5),
              ),
            ),
            SizedBox(
              width: cardWidth,
              height: 160,
              child: FuseStatCard(
                title: 'Aktif Kampanyalar',
                value: '$_activePromosCount',
                subtitle: 'Yayımda olanlar',
                icon: LucideIcons.megaphone,
                color: Colors.purple,
                onTap: () => setState(() => _selectedIndex = 16),
              ),
            ),
             SizedBox(
              width: cardWidth,
              height: 160,
              child: FuseStatCard(
                title: 'Bekleyen Yorumlar',
                value: '$_pendingReviewsCount',
                subtitle: _pendingReviewsCount > 0 ? 'Onay bekliyor' : 'Tümü incelendi',
                icon: LucideIcons.star,
                color: _pendingReviewsCount > 0 ? Colors.orange : Colors.grey,
                onTap: () => setState(() => _selectedIndex = 15),
              ),
            ),
            SizedBox(
              width: cardWidth,
              height: 160,
              child: FuseStatCard(
                title: 'Müşteriler',
                value: '$_customerCount',
                subtitle: 'Toplam kayıtlı',
                icon: LucideIcons.users,
                color: Colors.cyan,
                onTap: () => setState(() => _selectedIndex = 4),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildQuickActions() {
    return FuseQuickActionCard(
      title: 'Hızlı İşlemler',
      description: 'Sık kullanılan işlemlere hızlı erişim',
      icon: LucideIcons.zap,
      color: Colors.amber,
      actions: [
        QuickAction(
          label: 'Yeni Sipariş',
          icon: LucideIcons.plus,
          color: Colors.blue,
          onTap: () {
            Navigator.push(
              context, 
              MaterialPageRoute(builder: (context) => const CreateOrderScreen()),
            );
          },
        ),
        QuickAction(
          label: 'Ürün Ekle',
          icon: LucideIcons.package,
          color: Colors.green,
          onTap: () {},
        ),
        QuickAction(
          label: 'Stok Güncelle',
          icon: LucideIcons.refreshCw,
          color: Colors.orange,
          onTap: () {},
        ),
        QuickAction(
          label: 'Rapor Al',
          icon: LucideIcons.fileText,
          color: Colors.cyan,
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildRecentOrdersCard() {
    return Card(
      elevation: 0,
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Son Siparişler',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                TextButton.icon(
                  onPressed: () => setState(() => _selectedIndex = 2),
                  icon: const Icon(LucideIcons.arrowRight, size: 16),
                  label: const Text('Tümünü Gör'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_recentOrders.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Icon(LucideIcons.inbox, size: 48, color: Colors.grey.shade300),
                      const SizedBox(height: 16),
                      Text('Henüz sipariş yok', style: TextStyle(color: Colors.grey.shade500)),
                    ],
                  ),
                ),
              )
            else
              ...List.generate(
                _recentOrders.length > 5 ? 5 : _recentOrders.length,
                (index) => _buildOrderRow(_recentOrders[index]),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderRow(Order order) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: _getStatusColor(order.status).withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(LucideIcons.package, color: _getStatusColor(order.status), size: 18),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(order.customerName, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text('#${order.orderNumber}', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text('₺${order.total.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _getStatusColor(order.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  order.statusLabel,
                  style: TextStyle(color: _getStatusColor(order.status), fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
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


  String _getPageTitle(int index) {
    switch (index) {
      case 0: return 'Dashboard';
      case 1: return 'Analitik';
      case 2: return 'Siparişler';
      case 3: return 'Ürünler';
      case 4: return 'Müşteriler';
      case 5: return 'Stok Yönetimi';
      case 6: return 'Mağaza Ayarları';
      case 7: return 'Kullanıcılar';
      case 8: return 'Bildirimler';
      case 9: return 'Mesajlar';
      case 10: return 'Markalar';
      case 11: return 'Kategoriler';
      case 12: return 'Ödeme Ayarları';
      case 13: return 'Kuponlar';
      case 14: return 'Kargo Ayarları';
      case 15: return 'Değerlendirmeler';
      case 16: // Kampanyalar
        return 'Kampanyalar';
      case 17: // Mağazalar
        return 'Mağaza Yönetimi';
      case 18: // Stok Talepleri
        return 'Stok Talepleri';
      default: return 'Panel';
    }
  }

  String _getPageSubtitle(int index) {
    switch (index) {
      case 0: return 'Genel Bakış';
      case 1: return 'Performans Raporları';
      case 2: return 'Sipariş Yönetimi';
      case 3: return 'Ürün Listesi ve Düzenleme';
      case 4: return 'Müşteri Listesi';
      case 5: return 'Stok Takibi';
      case 6: return 'Genel Yapılandırma';
      case 7: return 'Yetkilendirme';
      case 8: return 'Sistem Bildirimleri';
      case 9: return 'Müşteri Mesajları';
      case 10: return 'Marka Yönetimi';
      case 11: return 'Kategori Ağacı';
      case 12: return 'Ödeme Yöntemleri';
      case 13: return 'İndirim Kodları';
      case 14: return 'Kargo Firmaları';
      case 15: return 'Yorum Denetimi';
      case 16: return 'Gelişmiş Kampanya Yönetimi';
      case 17: return 'Tüm Şubeler ve Ayarları';
      case 18: return 'Editör Stok İstekleri (Onay Bekleyen)';
      default: return '';
    }
  }
}
