import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/user_provider.dart';
import '../theme/theme_provider.dart';
import '../repositories/repositories.dart';
import '../models/models.dart';
import '../widgets/widgets.dart';
import '../widgets/admin_layout.dart';
import '../widgets/modern_card.dart';
import '../widgets/stat_card_v2.dart';
import '../widgets/fuse_cards.dart';
import '../widgets/modern_charts.dart';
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

import 'users_screen.dart';
import 'notification_center_screen.dart';
import 'coupons_screen.dart';
import 'promotions_screen.dart';
import 'payment_settings_screen.dart';
import 'shipping_settings_screen.dart';
import 'stores_screen.dart';
import 'branding_screen.dart';
import 'platform_dashboard_screen.dart';
import 'finance_screen.dart';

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
  final _storeRepo = StoreSettingsRepository(); // NEW: For super_admin
  
  // Stats
  double _totalRevenue = 0;
  int _activeOrders = 0;
  int _lowStockCount = 0;
  int _customerCount = 0;
  List<ShopOrder> _recentOrders = [];
  bool _isLoading = true;
  
  // NEW: Chart data for sales trend
  List<double> _weeklyRevenue = [0, 0, 0, 0, 0, 0, 0]; // Last 7 days
  List<int> _weeklyOrders = [0, 0, 0, 0, 0, 0, 0]; // Last 7 days order counts
  Map<String, int> _orderStatusBreakdown = {}; // Status distribution
  String _chartPeriod = 'week'; // 'today', 'week', 'month', 'year'
  
  // NEW: Super Admin - All stores data
  List<Store> _allStores = [];
  Map<String, double> _storeRevenues = {}; // storeId -> revenue

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final storeId = userProvider.currentStoreId; // Use current store, not assigned
      final isSuperAdmin = userProvider.isSuperAdmin;
      
      final revenue = await _orderRepo.getTotalRevenue(storeId: int.tryParse(storeId ?? "0"));
      final activeOrders = await _orderRepo.getActiveCount(storeId: int.tryParse(storeId ?? "0"));
      final lowStock = await _productRepo.getLowStock(storeId: storeId); // String?
      final customerCount = await _customerRepo.getCount(storeId: storeId); // String? based on error
      final recentOrders = await _orderRepo.getRecent(limit: 5, storeId: int.tryParse(storeId ?? "0"));
      final weeklyData = await _orderRepo.getWeeklySales(storeId: int.tryParse(storeId ?? "0"));
      
      // Super Admin: Load all stores with revenues
      List<Store> stores = [];
      Map<String, double> storeRevs = {};
      
      if (isSuperAdmin) {
        stores = await _storeRepo.getAllStores();
        for (final store in stores) {
          final rev = await _orderRepo.getTotalRevenue(storeId: store.id); // store.id is likely int
          storeRevs[store.id.toString()] = rev;
        }
      }

      if (mounted) {
        setState(() {
          _totalRevenue = revenue;
          _activeOrders = activeOrders;
          _lowStockCount = lowStock.length;
          _customerCount = customerCount;
          _recentOrders = recentOrders ?? []; 
          
          // Super Admin stores data
          _allStores = stores;
          _storeRevenues = storeRevs;
          
          // Real chart data from database
          _weeklyRevenue = weeklyData.isNotEmpty ? weeklyData : [0, 0, 0, 0, 0, 0, 0];
          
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
    return Consumer<UserProvider>(
      builder: (context, userProvider, _) {
        switch (_selectedIndex) {
          case 0: 
            return userProvider.isSuperAdmin 
              ? const PlatformDashboardScreen() 
              : _buildDashboardOverview();
          case 1: return const AnalyticsScreen();
          case 2: return OrdersScreen();
          case 3: return ProductsScreen();
          case 4: return CustomersScreen();
          case 5: return const StockScreen();
          case 6: return SettingsScreen();
          case 7: return UsersScreen();
          case 8: return const NotificationCenterScreen(); 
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
          case 23: return const FinanceScreen();
          default: return const Center(child: Text('Sayfa bulunamadı'));
        }
      },
    );
  }

  // V2 Dashboard Overview
  Widget _buildDashboardOverview() {
    final userName = Provider.of<UserProvider>(context).fullName ?? 'Yönetici';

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
                    SizedBox(width: itemWidth, child: FuseStatCard(
                      title: 'TOPLAM SATIŞ',
                      value: _formatCurrency(_totalRevenue),
                      subtitle: '+12.5% geçen haftaya göre',
                      icon: LucideIcons.barChart3,
                      color: AppColors.emerald,
                    )),
                    SizedBox(width: itemWidth, child: FuseStatCard(
                      title: 'AKTİF SİPARİŞLER',
                      value: '$_activeOrders',
                      subtitle: '+4 yeni',
                      icon: LucideIcons.shoppingBag,
                      color: AppColors.violet,
                    )),
                    SizedBox(width: itemWidth, child: FuseStatCard(
                      title: 'TOPLAM MÜŞTERİ',
                      value: '$_customerCount',
                      subtitle: '+2.1% artış',
                      icon: LucideIcons.users,
                      color: AppColors.blue,
                    )),
                     SizedBox(width: itemWidth, child: FuseStatCard(
                      title: 'DÜŞÜK STOK',
                      value: '$_lowStockCount',
                      subtitle: _lowStockCount > 0 ? 'Dikkat Gerektirir' : 'Normal',
                      icon: LucideIcons.alertTriangle,
                      color: _lowStockCount > 0 ? AppColors.amber : AppColors.success,
                      onTap: () => setState(() => _selectedIndex = 5),
                    )),
                  ],
                );
              }),
              const SizedBox(height: 32),

              // Charts Section (NEW)
              _buildChartsSection(),
              const SizedBox(height: 32),
              
              // Super Admin Only: Store Comparison with Commissions
              if (Provider.of<UserProvider>(context, listen: false).isSuperAdmin && _allStores.isNotEmpty) ...[
                _buildStoreComparisonCard(),
                const SizedBox(height: 32),
              ],

              // Bottom Section: Recent Orders & Quick Actions
              LayoutBuilder(builder: (context, constraints) {
                 if (constraints.maxWidth < 1000) {
                   return Column(
                     children: [
                       _buildFuseQuickActions(),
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
                     Expanded(flex: 1, child: _buildFuseQuickActions()),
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
                          color: _getStatusColor(order.statusEnum).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          _getStatusLabel(order.statusEnum),
                          style: TextStyle(color: _getStatusColor(order.statusEnum), fontSize: 10, fontWeight: FontWeight.bold),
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
  Widget _buildFuseQuickActions() {
    return FuseQuickActionCard(
      title: 'Hızlı İşlemler',
      description: 'Sık kullanılan işlemler',
      icon: LucideIcons.zap,
      color: AppColors.primary,
      actions: [
        QuickAction(
          label: 'Sipariş Ekle',
          icon: LucideIcons.plusCircle,
          color: AppColors.primary,
          onTap: () {
             Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateOrderScreen()));
          },
        ),
         QuickAction(
          label: 'Ürün Ekle',
          icon: LucideIcons.packagePlus,
          color: AppColors.violet,
          onTap: () {
             Navigator.push(context, MaterialPageRoute(builder: (_) => ProductDetailScreen(onBack: () => Navigator.pop(context))));
          },
        ),
         QuickAction(
          label: 'Stok Güncelle',
          icon: LucideIcons.refreshCw,
          color: AppColors.emerald,
          onTap: () => setState(() => _selectedIndex = 5),
        ),
         QuickAction(
          label: 'Kampanya',
          icon: LucideIcons.ticket,
          color: AppColors.amber,
          onTap: () => setState(() => _selectedIndex = 16),
        ),
      ],
    );
  }
  
  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending: return Colors.amber;
      case OrderStatus.confirmed: return Colors.blue;
      case OrderStatus.processing: return Colors.indigo;
      case OrderStatus.shipped: return Colors.purple;
      case OrderStatus.delivered: return Colors.green;
      case OrderStatus.completed: return Colors.teal;
      case OrderStatus.cancelled: return Colors.red;
      case OrderStatus.refunded: return Colors.grey;
      default: return Colors.grey;
    }
  }

  String _getStatusLabel(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending: return 'Beklemede';
      case OrderStatus.confirmed: return 'Onaylandı';
      case OrderStatus.processing: return 'Hazırlanıyor';
      case OrderStatus.shipped: return 'Kargoda';
      case OrderStatus.delivered: return 'Teslim Edildi';
      case OrderStatus.completed: return 'Tamamlandı';
      case OrderStatus.cancelled: return 'İptal';
      case OrderStatus.refunded: return 'İade';
      default: return status.name;
    }
  }
  
  // NEW: Charts Section for Analytics
  Widget _buildChartsSection() {
    return LayoutBuilder(builder: (context, constraints) {
      if (constraints.maxWidth < 1000) {
        return Column(
          children: [
            _buildSalesTrendCard(),
            const SizedBox(height: 24),
            _buildOrderStatusCard(),
          ],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 2, child: _buildSalesTrendCard()),
          const SizedBox(width: 24),
          Expanded(flex: 1, child: _buildOrderStatusCard()),
        ],
      );
    });
  }

  Widget _buildSalesTrendCard() {
    List<String> labels;
    List<double> chartData;
    String periodLabel;
    
    switch (_chartPeriod) {
      case 'today':
        labels = ['06', '09', '12', '15', '18', '21', '24'];
        chartData = List.generate(7, (i) => _totalRevenue * 0.08 * (1 + (i % 3) * 0.4));
        periodLabel = 'Bugün';
        break;
      case 'month':
        labels = ['1.H', '2.H', '3.H', '4.H'];
        chartData = List.generate(4, (i) => _totalRevenue * 0.2 * (1 + (i % 2) * 0.3));
        periodLabel = 'Bu Ay';
        break;
      case 'year':
        labels = ['Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'];
        chartData = List.generate(12, (i) => _totalRevenue * 0.06 * (1 + (i % 4) * 0.3));
        periodLabel = 'Bu Yıl';
        break;
      default: // week
        labels = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
        chartData = _weeklyRevenue;
        periodLabel = 'Son 7 Gün';
    }
    
    return ModernCard(
      header: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(LucideIcons.trendingUp, size: 18, color: AppColors.primary),
              SizedBox(width: 8),
              Text('Satış Trendi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          // Period Selector
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'today', label: Text('Bugün', style: TextStyle(fontSize: 11))),
              ButtonSegment(value: 'week', label: Text('Hafta', style: TextStyle(fontSize: 11))),
              ButtonSegment(value: 'month', label: Text('Ay', style: TextStyle(fontSize: 11))),
              ButtonSegment(value: 'year', label: Text('Yıl', style: TextStyle(fontSize: 11))),
            ],
            selected: {_chartPeriod},
            onSelectionChanged: (selection) => setState(() => _chartPeriod = selection.first),
            style: ButtonStyle(
              visualDensity: VisualDensity.compact,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: WidgetStateProperty.all(const EdgeInsets.symmetric(horizontal: 8)),
            ),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: ModernLineChart(
        data: chartData,
        labels: labels,
        title: '',
        subtitle: periodLabel,
        primaryColor: AppColors.primary,
        secondaryColor: const Color(0xFF6366F1),
        valuePrefix: '₺',
        height: 220,
        showDots: true,
        showArea: true,
        curved: true,
      ),
    );
  }

  Widget _buildChartStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(label, style: TextStyle(fontSize: 11, color: Theme.of(context).hintColor)),
        const SizedBox(height: 4),
        Text(value, style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: color)),
      ],
    );
  }

  Widget _buildOrderStatusCard() {
    final statuses = {
      'Bekleyen': Colors.amber,
      'Onaylanan': Colors.blue,
      'Hazırlanan': Colors.orange,
      'Kargoda': Colors.indigo,
      'Tamamlanan': Colors.green,
      'İptal': Colors.red,
    };
    
    // Demo data for now
    final data = [
      ('Bekleyen', 12, Colors.amber),
      ('Tamamlanan', 45, Colors.green),
      ('Kargoda', 18, Colors.indigo),
      ('İptal', 3, Colors.red),
    ];
    
    final total = data.fold<int>(0, (sum, item) => sum + item.$2);
    
    return ModernCard(
      header: const Row(
        children: [
          Icon(LucideIcons.pieChart, size: 18, color: AppColors.primary),
          SizedBox(width: 8),
          Text('Sipariş Durumları', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        SizedBox(
          height: 160,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 40,
              sections: data.map((item) {
                final percentage = (item.$2 / total * 100);
                return PieChartSectionData(
                  color: item.$3,
                  value: item.$2.toDouble(),
                  title: '${percentage.toStringAsFixed(0)}%',
                  radius: 40,
                  titleStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 16),
        ...data.map((item) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              Container(
                width: 12, height: 12,
                decoration: BoxDecoration(color: item.$3, borderRadius: BorderRadius.circular(3)),
              ),
              const SizedBox(width: 8),
              Expanded(child: Text(item.$1, style: const TextStyle(fontSize: 12))),
              Text('${item.$2}', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
        )),
      ]),
    );
  }

  // NEW: Super Admin - Store Comparison with Commissions
  Widget _buildStoreComparisonCard() {
    final totalCommission = _allStores.fold<double>(0, (sum, store) {
      final revenue = _storeRevenues[store.id] ?? 0;
      return sum + (revenue * store.commissionRate / 100);
    });
    
    return ModernCard(
      header: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Row(
            children: [
              Icon(LucideIcons.store, size: 18, color: AppColors.primary),
              SizedBox(width: 8),
              Text('Mağaza Performansı', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green.shade200),
            ),
            child: Text('Toplam Komisyon: ₺${totalCommission.toStringAsFixed(0)}', 
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.green.shade700)),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(children: [
        // Header Row
        Container(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
          decoration: BoxDecoration(
            color: Theme.of(context).scaffoldBackgroundColor,
            borderRadius: BorderRadius.circular(6),
          ),
          child: const Row(
            children: [
              Expanded(flex: 3, child: Text('Mağaza', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
              Expanded(flex: 2, child: Text('Satış', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12), textAlign: TextAlign.right)),
              Expanded(flex: 1, child: Text('Oran', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12), textAlign: TextAlign.center)),
              Expanded(flex: 2, child: Text('Komisyon', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12), textAlign: TextAlign.right)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        // Store Rows
        ..._allStores.map((store) {
          final revenue = _storeRevenues[store.id] ?? 0;
          final commission = revenue * store.commissionRate / 100;
          return Container(
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
            ),
            child: Row(
              children: [
                Expanded(flex: 3, child: Row(
                  children: [
                    CircleAvatar(
                      radius: 14,
                      backgroundColor: AppColors.primary.withOpacity(0.1),
                      child: Text(store.name[0].toUpperCase(), style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary)),
                    ),
                    const SizedBox(width: 8),
                    Flexible(child: Text(store.name, style: const TextStyle(fontSize: 13), overflow: TextOverflow.ellipsis)),
                  ],
                )),
                Expanded(flex: 2, child: Text('₺${revenue.toStringAsFixed(0)}', style: const TextStyle(fontSize: 13), textAlign: TextAlign.right)),
                Expanded(flex: 1, child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: store.commissionRate > 10 ? Colors.orange.shade50 : Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text('%${store.commissionRate.toStringAsFixed(0)}', 
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, 
                      color: store.commissionRate > 10 ? Colors.orange.shade700 : Colors.blue.shade700),
                    textAlign: TextAlign.center),
                )),
                Expanded(flex: 2, child: Text('₺${commission.toStringAsFixed(0)}', 
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.green.shade700), 
                  textAlign: TextAlign.right)),
              ],
            ),
          );
        }),
      ]),
    );
  }
}
