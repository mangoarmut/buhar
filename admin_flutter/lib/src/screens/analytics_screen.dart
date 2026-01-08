import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/theme_provider.dart';
import 'dart:ui';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../repositories/order_repository.dart';
import '../repositories/user_repository.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  final _orderRepo = OrderRepository();
  final _userRepo = UserRepository();
  
  bool _isLoading = true;
  int _selectedDays = 7;
  
  List<Map<String, dynamic>> _dailySales = [];
  List<Map<String, dynamic>> _dailyRegistrations = [];
  Map<String, int> _statusCounts = {};
  List<Map<String, dynamic>> _topProducts = [];

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    setState(() => _isLoading = true);
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final storeId = userProvider.currentStoreId;
      
      final dailySales = await _orderRepo.getDailySales(days: _selectedDays, storeId: int.tryParse(storeId ?? "0"));
      final dailyRegistrations = await _userRepo.getDailyRegistrations(days: _selectedDays);
      final statusCounts = await _orderRepo.getStatusCounts(storeId: int.tryParse(storeId ?? "0"));
      final topProducts = await _orderRepo.getTopSellingProducts(storeId: int.tryParse(storeId ?? "0"));
      
      if (mounted) {
        setState(() {
          _dailySales = dailySales;
          _dailyRegistrations = dailyRegistrations;
          _statusCounts = statusCounts;
          _topProducts = topProducts;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _exportData() {
    // Simple CSV generation for demonstration
    final buffer = StringBuffer();
    buffer.writeln('Date,Revenue,New Users');
    
    // A simple join assuming dates match (which they should as we generate comprehensive list)
    for (var i = 0; i < _dailySales.length; i++) {
       final sale = _dailySales[i];
       // Find matching registration entry if any
       final reg = _dailyRegistrations.firstWhere((e) => e['date'] == sale['date'], orElse: () => {'count': 0});
       buffer.writeln('${sale['date']},${sale['total']},${reg['count']}');
    }
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('CSV Verisi'),
        content: SelectableText(buffer.toString()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Kapat')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(),
          const SizedBox(height: 32),
          
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth > 1100) {
                return Column(
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 2, child: _buildRevenueChart()),
                        const SizedBox(width: 24),
                        Expanded(flex: 1, child: _buildStatusDistribution()),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildUserGrowthChart(),
                  ],
                );
              } else {
                return Column(
                  children: [
                    _buildRevenueChart(),
                    const SizedBox(height: 24),
                    _buildStatusDistribution(),
                    const SizedBox(height: 24),
                    _buildUserGrowthChart(),
                  ],
                );
              }
            },
          ),
          
          const SizedBox(height: 32),
          _buildTopProducts(),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 600;
        
        final titleSection = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Analitik',
              style: TextStyle(
                fontSize: isMobile ? 24 : 32,
                fontWeight: FontWeight.w800,
                color: Theme.of(context).textTheme.headlineMedium?.color,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Mağaza performansına genel bakış',
              style: TextStyle(
                fontSize: isMobile ? 13 : 16,
                color: Colors.blueGrey.shade400,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        );
        
        final actionsSection = Wrap(
          spacing: 12,
          runSpacing: 8,
          alignment: isMobile ? WrapAlignment.start : WrapAlignment.end,
          children: [
            // Date Filter
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Theme.of(context).dividerColor),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<int>(
                  value: _selectedDays,
                  items: const [
                    DropdownMenuItem(value: 7, child: Text('Son 7 Gün')),
                    DropdownMenuItem(value: 30, child: Text('Son 30 Gün')),
                    DropdownMenuItem(value: 90, child: Text('Son 3 Ay')),
                  ],
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedDays = val);
                      load();
                    }
                  },
                ),
              ),
            ),
            ElevatedButton.icon(
              onPressed: _exportData,
              icon: const Icon(LucideIcons.download, size: 18),
              label: Text(isMobile ? 'Dışa Aktar' : 'Dışa Aktar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 20, vertical: isMobile ? 12 : 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            IconButton(onPressed: load, icon: const Icon(LucideIcons.refreshCw)),
          ],
        );
        
        if (isMobile) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              titleSection,
              const SizedBox(height: 16),
              actionsSection,
            ],
          );
        }
        
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            titleSection,
            actionsSection,
          ],
        );
      },
    );
  }

  Widget _buildCard({required Widget child, required String title, required IconData icon, Color? headerColor}) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Theme.of(context).dividerColor),
        boxShadow: [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: (headerColor ?? Colors.blue).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: headerColor ?? Colors.blue, size: 20),
                ),
                const SizedBox(width: 16),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Divider(height: 1, thickness: 1, color: Theme.of(context).dividerColor),
          Padding(
            padding: const EdgeInsets.all(24),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _buildRevenueChart() {
    final List<Color> gradientColors = [
      Colors.blue.shade400,
      Colors.blue.shade600,
    ];

    // Determine interval for X-axis labels to avoid crowding
    // If 7 days, interval 1. If 30 days, interval 5. If 90 days, interval 15.
    double interval = 1;
    if (_selectedDays > 60) interval = 15;
    else if (_selectedDays > 14) interval = 5;

    return _buildCard(
      title: 'Gelir Grafiği',
      icon: LucideIcons.trendingUp,
      headerColor: Colors.blue,
      child: SizedBox(
        height: 350,
        child: LineChart(
          LineChartData(
            gridData: FlGridData(
              show: true,
              drawVerticalLine: false,
              horizontalInterval: _getMaxRevenue() / 5, 
              getDrawingHorizontalLine: (value) {
                return FlLine(
                  color: Colors.grey.withOpacity(0.1),
                  strokeWidth: 1,
                );
              },
            ),
            titlesData: FlTitlesData(
              show: true,
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  reservedSize: 30,
                  interval: interval,
                  getTitlesWidget: (value, meta) {
                    if (value.toInt() >= 0 && value.toInt() < _dailySales.length) {
                      final dateStr = _dailySales[value.toInt()]['date'] as String;
                      final date = DateTime.parse(dateStr);
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          '${date.day}/${date.month}',
                          style: TextStyle(
                            color: Colors.blueGrey.shade400,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
              leftTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: _getMaxRevenue() / 5,
                  reservedSize: 42,
                  getTitlesWidget: (value, meta) {
                    if (value == 0) return const Text('');
                    return Text(
                      '${(value / 1000).toStringAsFixed(1)}k',
                      style: TextStyle(
                        color: Colors.blueGrey.shade300,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                    );
                  },
                ),
              ),
            ),
            borderData: FlBorderData(show: false),
            minX: 0,
            maxX: (_dailySales.length - 1).toDouble(),
            minY: 0,
            lineBarsData: [
              LineChartBarData(
                spots: _dailySales.asMap().entries.map((e) {
                  return FlSpot(e.key.toDouble(), (e.value['total'] as double));
                }).toList(),
                isCurved: true,
                gradient: LinearGradient(colors: gradientColors),
                barWidth: 4,
                isStrokeCapRound: true,
                belowBarData: BarAreaData(
                  show: true,
                  gradient: LinearGradient(
                    colors: gradientColors.map((color) => color.withOpacity(0.15)).toList(),
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  double _getMaxRevenue() {
    double max = 0;
    for (var s in _dailySales) {
      if (s['total'] > max) max = s['total'];
    }
    return max == 0 ? 1000 : max * 1.2; // Add some headroom
  }

  Widget _buildUserGrowthChart() {
    final List<Color> gradientColors = [AppColors.emerald, AppColors.emerald];
    
     // Determine interval
    double interval = 1;
    if (_selectedDays > 60) interval = 15;
    else if (_selectedDays > 14) interval = 5;

    return _buildCard(
      title: 'Kullanıcı Büyümesi (Yeni Üyeler)',
      icon: LucideIcons.users,
      headerColor: AppColors.emerald,
      child: SizedBox(
        height: 300,
        child: BarChart(
          BarChartData(
            barGroups: _dailyRegistrations.asMap().entries.map((e) {
              return BarChartGroupData(
                x: e.key,
                barRods: [
                  BarChartRodData(
                    toY: (e.value['count'] as int).toDouble(),
                    color: AppColors.emerald,
                    width: _selectedDays > 30 ? 4 : 12,
                    borderRadius: BorderRadius.circular(4),
                  )
                ]
              );
            }).toList(),
            gridData: FlGridData(show: false),
            titlesData: FlTitlesData(
              leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: true, reservedSize: 30)),
              rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
              bottomTitles: AxisTitles(
                sideTitles: SideTitles(
                  showTitles: true,
                  interval: interval,
                  getTitlesWidget: (value, meta) {
                     if (value.toInt() >= 0 && value.toInt() < _dailyRegistrations.length) {
                      final dateStr = _dailyRegistrations[value.toInt()]['date'] as String;
                      final date = DateTime.parse(dateStr);
                      return Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: Text(
                          '${date.day}/${date.month}',
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 10),
                        ),
                      );
                    }
                    return const Text('');
                  },
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusDistribution() {
    return _buildCard(
      title: 'Sipariş Durumu',
      icon: LucideIcons.pieChart,
      headerColor: AppColors.primary,
      child: Column(
        children: [
          SizedBox(
            height: 220,
            child: PieChart(
              PieChartData(
                sectionsSpace: 4,
                centerSpaceRadius: 60,
                startDegreeOffset: -90,
                sections: _statusCounts.entries.map((e) {
                  final color = _getStatusColor(e.key);
                  return PieChartSectionData(
                    color: color,
                    value: e.value.toDouble(),
                    title: '${e.value}',
                    radius: 30, // Thicker ring
                    titleStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                    badgeWidget: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardTheme.color,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 4),
                        ],
                      ),
                      child: Icon(
                        _getStatusIcon(e.key),
                        size: 14,
                        color: color,
                      ),
                    ),
                    badgePositionPercentageOffset: 1.4,
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Wrap(
            spacing: 16,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: _statusCounts.entries.map((e) {
              return _buildLegendItem(
                label: _getStatusLabel(e.key),
                count: e.value,
                color: _getStatusColor(e.key),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildLegendItem({required String label, required int count, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: color.withOpacity(0.08),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color.withOpacity(0.8),
            ),
          ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopProducts() {
    return _buildCard(
      title: 'En Çok Satanlar',
      icon: LucideIcons.trophy,
      headerColor: Colors.amber,
      child: _topProducts.isEmpty
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(32.0),
                child: Text('Henüz veri yok'),
              ),
            )
          : Column(
              children: [
                // Header Row
                Row(
                  children: [
                    Expanded(
                      flex: 3, 
                      child: Text('ÜRÜN', style: TextStyle(color: Colors.grey.shade400, fontSize: 12, fontWeight: FontWeight.bold))
                    ),
                    Expanded(
                      flex: 1, 
                      child: Text('ADET', style: TextStyle(color: Colors.grey.shade400, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.center)
                    ),
                    Expanded(
                      flex: 1, 
                      child: Text('GELİR', style: TextStyle(color: Colors.grey.shade400, fontSize: 12, fontWeight: FontWeight.bold), textAlign: TextAlign.right)
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _topProducts.length,
                  separatorBuilder: (c, i) => const Divider(height: 32, thickness: 0.5),
                  itemBuilder: (context, index) {
                    final p = _topProducts[index];
                    return Row(
                      children: [
                        // Rank Badge
                        Container(
                          width: 28,
                          height: 28,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: index < 3 ? Colors.amber.shade100 : Theme.of(context).canvasColor,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: index < 3 ? Colors.amber.shade800 : Colors.grey.shade600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // Product Name
                        Expanded(
                          flex: 3,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                p['name'],
                                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                        // Quantity
                        Expanded(
                          flex: 1,
                          child: Container(
                            alignment: Alignment.center,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Theme.of(context).canvasColor,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                '${p['quantity']}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blueGrey.shade700,
                                ),
                              ),
                            ),
                          ),
                        ),
                        // Revenue
                        Expanded(
                          flex: 1,
                          child: Text(
                            '₺${(p['revenue'] as double).toStringAsFixed(0)}',
                            style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.green),
                            textAlign: TextAlign.right,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending': return Colors.amber;
      case 'confirmed': return Colors.blue;
      case 'processing': return Colors.indigo;
      case 'shipped': return Colors.blueGrey;
      case 'delivered': return Colors.teal;
      case 'completed': return Colors.green;
      case 'cancelled': return Colors.red;
      case 'refunded': return Colors.blueGrey;
      default: return Colors.grey;
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending': return LucideIcons.clock;
      case 'confirmed': return LucideIcons.checkSquare;
      case 'processing': return LucideIcons.loader;
      case 'shipped': return LucideIcons.truck;
      case 'delivered': return LucideIcons.packageCheck;
      case 'completed': return LucideIcons.checkCircle;
      case 'cancelled': return LucideIcons.xCircle;
      default: return LucideIcons.helpCircle;
    }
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
      case 'refunded': return 'İade';
      default: return status;
    }
  }
}
