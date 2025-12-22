import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import '../theme/theme_provider.dart';
import '../repositories/repositories.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import '../widgets/admin_layout.dart';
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
import 'stock_screen.dart'; // [NEW]
import 'create_order_screen.dart';
import 'product_detail_screen.dart';
import 'stock_requests_screen.dart'; // [NEW]
import 'coming_soon_screen.dart';
import 'users_screen.dart';
import 'notifications_screen.dart'; // [NEW]
import 'coupons_screen.dart'; // [NEW]
import 'promotions_screen.dart'; // [NEW]
import 'payment_settings_screen.dart'; // [NEW]
import 'shipping_settings_screen.dart'; // [NEW]
import 'stores_screen.dart'; // [NEW]

class DashboardScreen extends StatefulWidget {
  final int initialIndex;
  const DashboardScreen({super.key, this.initialIndex = 0});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _loadDashboardData();
  }
  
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



  Future<void> _loadDashboardData() async {
    try {
      final revenue = await _orderRepo.getTotalRevenue();
      final activeOrders = await _orderRepo.getActiveCount();
      final lowStock = await _productRepo.getLowStock();
      final customerCount = await _customerRepo.getCount();
      final recentOrders = await _orderRepo.getRecent(limit: 5);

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
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Formatting helpers like _formatCurrency, _formatTimeAgo... (omitted for brevity if unchanged, but putting them here to be safe)
  String _formatCurrency(double value) {
    return '₺${value.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    )}';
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

  String _formatTimeAgo(DateTime? dateTime) {
      if (dateTime == null) return '';
      final diff = DateTime.now().difference(dateTime);
      if (diff.inMinutes < 1) return 'Az önce';
      if (diff.inMinutes < 60) return '${diff.inMinutes} dk önce';
      if (diff.inHours < 24) return '${diff.inHours} saat önce';
      return '${diff.inDays} gün önce';
  }

  String _getTitle() {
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
    // AdminLayout handles the Scaffold, Sidebar (Responsive), and Header
    return AdminLayout(
      selectedIndex: _selectedIndex,
      onDestinationSelected: (index) {
        setState(() => _selectedIndex = index);
      },
      title: _getTitle(),
      actions: [
        // Removed Dark Mode Toggle per user request
        IconButton(
          icon: const Icon(LucideIcons.messageSquare),
          onPressed: () => setState(() => _selectedIndex = 9), // Messages
        ),
      ],
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    switch (_selectedIndex) {
      case 0: // Dashboard
        return _buildDashboardOverview();
      case 1: // Analytics
        return const AnalyticsScreen();
      case 2: // Orders
        return OrdersScreen();
      case 3: // Products
        return ProductsScreen();
      case 4: // Customers
        return CustomersScreen();
      case 5: // Inventory
        return const StockScreen();
      case 6: // Settings
        return SettingsScreen();
      case 7: // Users
        return UsersScreen();
      case 8: // Notifications
        return const NotificationsScreen(); 
      case 9: // Messages
        return MessagesScreen();
      case 10: // Brands
        return const BrandsScreen();
      case 11: // Categories
        return const CategoriesScreen();
      case 12: // Payments
        return const PaymentSettingsScreen();
      case 13: // Coupons
        return const CouponsScreen();
      case 14: // Shipping
        return const ShippingSettingsScreen();
      case 15: // Reviews
        return const ReviewsScreen();
      case 16: // Campaigns
        return const PromotionsScreen();
      case 17: // Stores
        return const StoresScreen();
      case 18: // Stock Requests
        return const StockRequestsScreen();
      case 19: // Pages
        return const PagesScreen();
      case 20: // Blog
        return const BlogScreen();
      case 21: // Attributes
        return const AttributeListScreen();
      default:
        return const Center(child: Text('Sayfa bulunamadı'));
    }
  }

  Widget _buildDashboardOverview() {
    final user = Supabase.instance.client.auth.currentUser;
    final userName = user?.userMetadata?['first_name'] ?? 'Admin';

    return Container(
          color: Theme.of(context).colorScheme.background,
          child: _isLoading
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
                ),
        );
  }

  Widget _buildWelcomeHeader(String userName) {
    return LayoutBuilder(
      builder: (context, constraints) {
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
                        '$_activeOrders aktif sipariş ve ${_recentOrders.length} yeni güncelleme var',
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 15,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
        );
      },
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
          crossAxisCount = 4; // Desktop (4 columns)
        }

        final gap = 24.0;
        // Approximation for spacing
        final availableWidth = constraints.maxWidth;
        final cardWidth = (availableWidth - (gap * (crossAxisCount - 1))) / crossAxisCount;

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
                color: AppColors.primary,
                onTap: () => setState(() => _selectedIndex = 1), // Analytics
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
                color: Colors.blue, 
                onTap: () => setState(() => _selectedIndex = 2), // Orders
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
                onTap: () => setState(() => _selectedIndex = 5), // Stock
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
                onTap: () => setState(() => _selectedIndex = 4), // Customers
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
          onTap: () {
             Navigator.push(
              context, 
              MaterialPageRoute(
                builder: (context) => ProductDetailScreen(onBack: () => Navigator.pop(context)), 
              ), 
            );
          },
        ),
        QuickAction(
          label: 'Stok Güncelle',
          icon: LucideIcons.refreshCw,
          color: Colors.orange,
          onTap: () => setState(() => _selectedIndex = 5), // Stock Screen
        ),
        QuickAction(
          label: 'Rapor Al',
          icon: LucideIcons.fileText,
          color: Colors.cyan,
          onTap: () => setState(() => _selectedIndex = 1), // Analytics Screen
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

  // Stat Card & List Item Templates (unchanged mostly)
  Widget _buildStatCard(String title, String value, IconData icon, Color color, String trend, {VoidCallback? onTap}) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(icon, color: color, size: 22),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(trend, style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const Spacer(),
              Text(title, style: TextStyle(fontSize: 12, color: Colors.grey.shade500, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              const SizedBox(height: 4),
              Text(value, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, letterSpacing: -0.5)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrderListItem(String name, String id, String time, String price, String status, Color statusColor) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: statusColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(LucideIcons.package, color: statusColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text('$id • $time', style: TextStyle(fontSize: 12, color: Colors.blueGrey.shade400)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(price, style: const TextStyle(fontWeight: FontWeight.bold)),
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: statusColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(status, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

