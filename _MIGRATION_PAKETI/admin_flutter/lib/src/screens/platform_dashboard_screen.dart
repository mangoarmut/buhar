import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:intl/intl.dart';
import '../repositories/platform_repository.dart';
import '../theme/app_colors.dart';
import '../widgets/modern_card.dart';
import '../widgets/modern_charts.dart';
import '../widgets/responsive_layout.dart';

class PlatformDashboardScreen extends StatefulWidget {
  const PlatformDashboardScreen({super.key});

  @override
  State<PlatformDashboardScreen> createState() => _PlatformDashboardScreenState();
}

class _PlatformDashboardScreenState extends State<PlatformDashboardScreen> {
  final _platformRepo = PlatformRepository();
  bool _isLoading = true;
  PlatformMetrics? _metrics;
  List<Map<String, dynamic>> _recentOrders = [];
  
  // Demo data for charts
  final List<_StorePerformance> _storePerformances = [];
  final List<double> _monthlyPlatformRevenue = [];
  final Map<String, double> _orderStatusDist = {};

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    try {
      final metrics = await _platformRepo.getPlatformMetrics();
      final orders = await _platformRepo.getRecentOrders(limit: 5);
      
      // Real data from repository
      final storeComparison = await _platformRepo.getStoreComparison();
      final statusDist = await _platformRepo.getOrderStatusDistribution();
      final monthlyRev = await _platformRepo.getMonthlyPlatformRevenue();
      
      // Convert store comparison to _StorePerformance list
      final colors = [AppColors.primary, const Color(0xFF22C55E), const Color(0xFF8B5CF6), const Color(0xFFF59E0B), const Color(0xFF0EA5E9)];
      final stores = storeComparison.take(5).map((s) {
        final idx = storeComparison.indexOf(s);
        return _StorePerformance(
          s['store_name'] as String,
          (s['revenue'] as num).toDouble(),
          s['order_count'] as int,
          colors[idx % colors.length],
        );
      }).toList();

      if (mounted) {
        setState(() {
          _metrics = metrics;
          _recentOrders = orders;
          _storePerformances.clear();
          _storePerformances.addAll(stores);
          _monthlyPlatformRevenue.clear();
          _monthlyPlatformRevenue.addAll(monthlyRev);
          _orderStatusDist.clear();
          _orderStatusDist.addAll(statusDist);
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Platform dashboard error: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6)],
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(LucideIcons.globe, size: 24, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Platform Dashboard', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  Text('Tüm mağazaların genel görünümü', style: TextStyle(color: theme.hintColor)),
                ],
              ),
              const Spacer(),
              // Refresh button
              IconButton.filled(
                onPressed: _loadData,
                icon: const Icon(LucideIcons.refreshCw, size: 18),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.primary.withOpacity(0.1),
                  foregroundColor: AppColors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Hero Stats Row with Sparklines
          ResponsiveStatRow(
            spacing: 16,
            children: [
              _buildHeroStat('Toplam Gelir', currencyFormat.format(_metrics?.totalRevenue ?? 0), LucideIcons.dollarSign, const Color(0xFF22C55E), 12.5),
              _buildHeroStat('Komisyon Geliri', currencyFormat.format((_metrics?.totalRevenue ?? 0) * 0.10), LucideIcons.percent, const Color(0xFF6366F1), 8.3),
              _buildHeroStat('Aktif Mağaza', '${_metrics?.totalStores ?? 0}', LucideIcons.store, const Color(0xFF0EA5E9), null),
              _buildHeroStat('Toplam Sipariş', '${_metrics?.totalOrders ?? 0}', LucideIcons.shoppingCart, const Color(0xFFF59E0B), 15.2),
            ],
          ),
          const SizedBox(height: 24),

          // Main Content Row
          ResponsiveTwoColumn(
            first: _buildRevenueChart(theme),
            second: _buildStorePerformance(theme, currencyFormat),
            firstFlex: 2,
            secondFlex: 1,
            spacing: 24,
          ),
          const SizedBox(height: 24),

          // Bottom Row
          ResponsiveTwoColumn(
            first: _buildOrderStatusCard(theme),
            second: _buildRecentOrdersCard(theme, currencyFormat),
            firstFlex: 1,
            secondFlex: 2,
            spacing: 24,
          ),
        ],
      ),
    );
  }

  Widget _buildHeroStat(String title, String value, IconData icon, Color color, double? change) {
    final theme = Theme.of(context);
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const Spacer(),
              if (change != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.trending_up, size: 12, color: Colors.green),
                      const SizedBox(width: 4),
                      Text('$change%', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green)),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Text(value, style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(title, style: TextStyle(fontSize: 13, color: theme.hintColor)),
        ],
      ),
    );
  }

  Widget _buildRevenueChart(ThemeData theme) {
    final labels = ['Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'];
    
    return ModernCard(
      header: Row(
        children: [
          const Icon(LucideIcons.trendingUp, size: 18, color: Color(0xFF6366F1)),
          const SizedBox(width: 8),
          const Text('Platform Gelir Trendi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: theme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text('2026', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: theme.primaryColor)),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: ModernLineChart(
        data: _monthlyPlatformRevenue,
        labels: labels,
        primaryColor: const Color(0xFF6366F1),
        secondaryColor: const Color(0xFF8B5CF6),
        height: 220,
      ),
    );
  }

  Widget _buildStorePerformance(ThemeData theme, NumberFormat currencyFormat) {
    final totalRevenue = _storePerformances.fold(0.0, (sum, s) => sum + s.revenue);
    
    return ModernCard(
      header: const Row(
        children: [
          Icon(LucideIcons.barChart2, size: 18, color: Color(0xFF22C55E)),
          SizedBox(width: 8),
          Text('Mağaza Performansı', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: _storePerformances.map((store) {
          final percent = totalRevenue > 0 ? (store.revenue / totalRevenue * 100) : 0;
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(width: 8, height: 8, decoration: BoxDecoration(color: store.color, borderRadius: BorderRadius.circular(2))),
                    const SizedBox(width: 8),
                    Expanded(child: Text(store.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))),
                    Text(currencyFormat.format(store.revenue), style: TextStyle(fontSize: 12, color: theme.hintColor)),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: percent / 100,
                          backgroundColor: theme.dividerColor,
                          valueColor: AlwaysStoppedAnimation(store.color),
                          minHeight: 6,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text('${percent.toStringAsFixed(0)}%', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: store.color)),
                  ],
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildOrderStatusCard(ThemeData theme) {
    return ModernCard(
      header: const Row(
        children: [
          Icon(LucideIcons.pieChart, size: 18, color: Color(0xFFF59E0B)),
          SizedBox(width: 8),
          Text('Sipariş Durumu', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: ModernDonutChart(
        data: _orderStatusDist,
        colors: const [Color(0xFF22C55E), Color(0xFF0EA5E9), Color(0xFFF59E0B), Color(0xFFEF4444)],
        size: 140,
        centerValue: '${_metrics?.totalOrders ?? 0}',
        centerLabel: 'Sipariş',
      ),
    );
  }

  Widget _buildRecentOrdersCard(ThemeData theme, NumberFormat currencyFormat) {
    return ModernCard(
      header: Row(
        children: [
          const Icon(LucideIcons.clock, size: 18, color: Color(0xFF0EA5E9)),
          const SizedBox(width: 8),
          const Text('Son Siparişler', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const Spacer(),
          TextButton(
            onPressed: () {},
            child: const Text('Tümünü Gör', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
      padding: EdgeInsets.zero,
      child: _recentOrders.isEmpty
          ? const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: Text('Henüz sipariş yok')),
            )
          : Column(
              children: _recentOrders.map((order) {
                final storeName = order['stores']?['name'] ?? 'Bilinmeyen Mağaza';
                final status = order['status'] ?? 'pending';
                final statusColor = status == 'completed' ? Colors.green 
                                  : status == 'processing' ? Colors.blue 
                                  : status == 'cancelled' ? Colors.red 
                                  : Colors.orange;
                
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border(bottom: BorderSide(color: theme.dividerColor)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: statusColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(LucideIcons.shoppingBag, size: 16, color: statusColor),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('#${order['id'].toString().substring(0, 8)}', style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                            Row(
                              children: [
                                Icon(LucideIcons.store, size: 12, color: theme.hintColor),
                                const SizedBox(width: 4),
                                Text(storeName, style: TextStyle(fontSize: 11, color: theme.hintColor)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(currencyFormat.format(order['total_amount'] ?? 0), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: statusColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _getStatusLabel(status),
                              style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: statusColor),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }

  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending': return 'Beklemede';
      case 'confirmed': return 'Onaylandı';
      case 'processing': return 'İşleniyor';
      case 'shipped': return 'Kargoda';
      case 'delivered': return 'Teslim Edildi';
      case 'completed': return 'Tamamlandı';
      case 'cancelled': return 'İptal';
      default: return status;
    }
  }
}

class _StorePerformance {
  final String name;
  final double revenue;
  final int orders;
  final Color color;

  _StorePerformance(this.name, this.revenue, this.orders, this.color);
}
