import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../repositories/platform_repository.dart';
import '../widgets/stat_card_v2.dart';
import '../widgets/modern_card.dart';
import 'package:intl/intl.dart';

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

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    
    final metrics = await _platformRepo.getPlatformMetrics();
    final orders = await _platformRepo.getRecentOrders(limit: 5);
    
    if (mounted) {
      setState(() {
        _metrics = metrics;
        _recentOrders = orders;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺');

    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                const Icon(LucideIcons.globe, size: 32, color: Colors.blue),
                const SizedBox(width: 12),
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Platform Dashboard',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      'Tüm mağazaların genel görünümü',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Metrics Grid
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.5,
              children: [
                StatCardV2(
                  title: 'Toplam Mağaza',
                  value: _metrics!.totalStores.toString(),
                  icon: LucideIcons.store,
                  iconColor: const Color(0xFF0EA5E9), // Sky blue
                ),
                StatCardV2(
                  title: 'Toplam Sipariş',
                  value: _metrics!.totalOrders.toString(),
                  icon: LucideIcons.shoppingCart,
                  iconColor: const Color(0xFF10B981), // Emerald
                ),
                StatCardV2(
                  title: 'Toplam Gelir',
                  value: currencyFormat.format(_metrics!.totalRevenue),
                  icon: LucideIcons.dollarSign,
                  iconColor: const Color(0xFF8B5CF6), // Violet (subtle)
                ),
                StatCardV2(
                  title: 'Toplam Müşteri',
                  value: _metrics!.totalCustomers.toString(),
                  icon: LucideIcons.users,
                  iconColor: const Color(0xFF64748B), // Slate
                ),
              ],
            ),
            const SizedBox(height: 32),

            // Recent Orders
            ModernCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(LucideIcons.clock, size: 20),
                      SizedBox(width: 8),
                      Text(
                        'Son Siparişler (Tüm Mağazalar)',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (_recentOrders.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text('Henüz sipariş yok'),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _recentOrders.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (context, index) {
                        final order = _recentOrders[index];
                        final storeName = order['stores']?['name'] ?? 'Bilinmeyen Mağaza';
                        
                        return ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(LucideIcons.shoppingBag, color: Colors.blue),
                          ),
                          title: Text('Sipariş #${order['id'].toString().substring(0, 8)}'),
                          subtitle: Text(storeName),
                          trailing: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                currencyFormat.format(order['total_amount'] ?? 0),
                                style: const TextStyle(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                order['status'] ?? '',
                                style: TextStyle(
                                  color: order['status'] == 'completed' ? Colors.green : Colors.orange,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
