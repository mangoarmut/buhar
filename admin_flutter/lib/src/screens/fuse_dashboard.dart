import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../widgets/widgets.dart';
import '../repositories/repositories.dart';
import '../models/models.dart';
import 'orders_screen.dart';
import 'products_screen.dart';
import 'customers_screen.dart';
import 'users_screen.dart';
import 'stock_screen.dart';
import 'settings_screen.dart';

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
    _loadDashboardData();
  }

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

    return Scaffold(
      body: Row(
        children: [
          // Fuse Sidebar
          FuseSidebar(
            selectedIndex: _selectedIndex,
            onItemSelected: (index) => setState(() => _selectedIndex = index),
            onLogout: _handleLogout,
          ),
          
          // Main Content
          Expanded(
            child: Container(
              color: const Color(0xFFF8FAFC), // Light gray background
              child: _buildContent(userName),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(String userName) {
    // Route based on selected index
    switch (_selectedIndex) {
      case 2: // Siparişler
        return const OrdersScreen();
      case 3: // Ürünler
        return const ProductsScreen();
      case 4: // Müşteriler
        return const CustomersScreen();
      case 5: // Stok
        return const StockScreen();
      case 6: // Mağaza Ayarları
        return const SettingsScreen();
      case 7: // Kullanıcılar
        return const UsersScreen();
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
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Quick Actions
                      Expanded(
                        flex: 1,
                        child: _buildQuickActions(),
                      ),
                      const SizedBox(width: 24),
                      // Recent Orders
                      Expanded(
                        flex: 2,
                        child: _buildRecentOrdersCard(),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
  }

  Widget _buildWelcomeHeader(String userName) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hoşgeldin, $userName! 👋',
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1E293B),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${_activeOrders} aktif sipariş ve ${_recentOrders.length} yeni güncelleme var',
              style: TextStyle(
                color: Colors.grey.shade600,
                fontSize: 15,
              ),
            ),
          ],
        ),
        Row(
          children: [
            _buildHeaderButton('Mesajlar', LucideIcons.mail, Colors.blue),
            const SizedBox(width: 12),
            _buildHeaderButton('Ayarlar', LucideIcons.settings, Colors.green),
          ],
        ),
      ],
    );
  }

  Widget _buildHeaderButton(String label, IconData icon, Color color) {
    return ElevatedButton.icon(
      onPressed: () {},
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
        final cardWidth = (constraints.maxWidth - 72) / 4; // 4 columns with gaps
        return Wrap(
          spacing: 24,
          runSpacing: 24,
          children: [
            SizedBox(
              width: cardWidth,
              height: 180,
              child: FuseStatCard(
                title: 'Toplam Satış',
                value: _formatCurrency(_totalRevenue),
                subtitle: 'Tüm zamanlar',
                icon: LucideIcons.trendingUp,
                color: Colors.blue,
                menuItems: [
                  const PopupMenuItem(value: 'export', child: Text('Dışa Aktar')),
                  const PopupMenuItem(value: 'details', child: Text('Detaylar')),
                ],
              ),
            ),
            SizedBox(
              width: cardWidth,
              height: 180,
              child: FuseStatCard(
                title: 'Aktif Siparişler',
                value: '$_activeOrders',
                subtitle: 'İşlem bekliyor',
                icon: LucideIcons.shoppingCart,
                color: Colors.orange,
                onTap: () => setState(() => _selectedIndex = 2),
              ),
            ),
            SizedBox(
              width: cardWidth,
              height: 180,
              child: FuseStatCard(
                title: 'Kritik Stok',
                value: '$_lowStockCount',
                subtitle: _lowStockCount > 0 ? 'Dikkat gerekiyor' : 'Stok yeterli',
                icon: LucideIcons.alertTriangle,
                color: _lowStockCount > 0 ? Colors.red : Colors.green,
              ),
            ),
            SizedBox(
              width: cardWidth,
              height: 180,
              child: FuseStatCard(
                title: 'Müşteriler',
                value: '$_customerCount',
                subtitle: 'Toplam kayıtlı',
                icon: LucideIcons.users,
                color: Colors.purple,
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
          onTap: () {},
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
          color: Colors.purple,
          onTap: () {},
        ),
      ],
    );
  }

  Widget _buildRecentOrdersCard() {
    return Card(
      elevation: 0,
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
        border: Border(bottom: BorderSide(color: Colors.grey.shade200)),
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
}
