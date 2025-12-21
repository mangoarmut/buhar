import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../repositories/repositories.dart';
import '../models/models.dart';
import '../widgets/admin_layout.dart';
import 'orders_screen.dart';
import 'analytics_screen.dart';
import 'attribute_list_screen.dart';
import 'products_screen.dart';
import 'customers_screen.dart';
import 'settings_screen.dart';
import 'messages_screen.dart';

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
      case 6: return 'Mesajlar';
      case 7: return 'Ayarlar';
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
      body: _buildContent(),
    );
  }

  Widget _buildContent() {
    switch (_selectedIndex) {
      case 1:
        return const AnalyticsScreen();
      case 2:
        return ProductsScreen();
      case 3:
        return const AttributeListScreen();
      case 4:
        return OrdersScreen();
      case 5:
        return CustomersScreen();
      case 6:
        return MessagesScreen();
      case 7:
        return SettingsScreen();
      case 0:
      default:
        return Container(
          color: Theme.of(context).colorScheme.background,
          child: _isLoading
              ? const Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                  onRefresh: _loadDashboardData,
                  child: ListView( // Changed from CustomScrollView for simplicity inside Layout
                    padding: const EdgeInsets.all(24),
                    children: [
                      // Header is handled by AdminLayout now, but we can add Title
                      Text('Özet Durum', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 24),

                      // Stats Grid
                      LayoutBuilder(
                        builder: (context, constraints) {
                          int crossAxisCount = constraints.maxWidth > 1200 ? 4 : constraints.maxWidth > 800 ? 2 : 1;
                          return GridView.count(
                            crossAxisCount: crossAxisCount,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            childAspectRatio: 2.2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            children: [
                              _buildStatCard('TOPLAM SATIŞ', _formatCurrency(_totalRevenue), LucideIcons.trendingUp, Colors.blue, 'Toplam'),
                              _buildStatCard('AKTİF SİPARİŞLER', '$_activeOrders', LucideIcons.shoppingBag, Colors.orange, 'Canlı'),
                              _buildStatCard('KRİTİK STOK', '$_lowStockCount', LucideIcons.package, Colors.red, _lowStockCount > 0 ? 'Dikkat' : 'OK'),
                              _buildStatCard('MÜŞTERİ', '$_customerCount', LucideIcons.users, Colors.green, 'Toplam'),
                            ],
                          );
                        }
                      ),
                      
                      const SizedBox(height: 32),
                      
                      // Recent Orders
                         Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Son Siparişler', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                              TextButton(onPressed: () { setState(() => _selectedIndex = 4); }, child: const Text('Tümünü Gör')),
                            ],
                          ),
                          const SizedBox(height: 16),
                          ..._recentOrders.map((order) => _buildOrderListItem(
                            order.customerName,
                            '#${order.orderNumber}',
                            _formatTimeAgo(order.createdAt),
                            _formatCurrency(order.total),
                            order.statusLabel,
                            _getStatusColor(order.status),
                          )),
                          if (_recentOrders.isEmpty)
                            const Padding(
                              padding: EdgeInsets.all(16),
                              child: Text('Henüz sipariş yok', style: TextStyle(color: Colors.grey)),
                            ),
                    ],
                  ),
                ),
        );
    }
  }

  // Stat Card & List Item Templates (unchanged mostly)
  Widget _buildStatCard(String title, String value, IconData icon, Color color, String trend) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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

