import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../repositories/repositories.dart';
import '../theme/app_colors.dart';
import '../widgets/modern_card.dart';
import '../widgets/modern_charts.dart';
import '../widgets/responsive_layout.dart';

/// Finance Screen - Store Owner Financial Dashboard
class FinanceScreen extends StatefulWidget {
  const FinanceScreen({super.key});

  @override
  State<FinanceScreen> createState() => _FinanceScreenState();
}

class _FinanceScreenState extends State<FinanceScreen> {
  final _orderRepo = OrderRepository();
  
  // Stats
  double _totalRevenue = 0;
  double _thisMonthRevenue = 0;
  double _platformCommission = 0;
  double _netRevenue = 0;
  double _pendingPayout = 0;
  int _totalOrders = 0;
  int _thisMonthOrders = 0;
  
  // Transaction history
  List<_Transaction> _recentTransactions = [];
  
  // Weekly revenue for sparkline
  List<double> _weeklyRevenue = [];
  
  // Monthly revenue for chart
  List<double> _monthlyRevenue = [];
  
  bool _isLoading = true;
  String _selectedPeriod = 'month'; // 'week', 'month', 'year'

  @override
  void initState() {
    super.initState();
    _loadFinanceData();
  }

  Future<void> _loadFinanceData() async {
    setState(() => _isLoading = true);
    
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final storeId = userProvider.currentStoreId;
      
      // Load real revenue data
      final revenue = await _orderRepo.getTotalRevenue(storeId: int.tryParse(storeId ?? "0"));
      final thisMonthRev = await _orderRepo.getThisMonthRevenue(storeId: int.tryParse(storeId ?? "0"));
      final orderCount = await _orderRepo.getCount(storeId: int.tryParse(storeId ?? "0"));
      
      // Real chart data
      final weeklyData = await _orderRepo.getWeeklySales(storeId: int.tryParse(storeId ?? "0"));
      final monthlyData = await _orderRepo.getMonthlyRevenue(storeId: int.tryParse(storeId ?? "0"));
      
      // Commission calculation (10%)
      final commission = revenue * 0.10;
      final net = revenue - commission;
      
      // Recent orders as transactions
      final recentOrders = await _orderRepo.getRecent(limit: 5, storeId: int.tryParse(storeId ?? "0"));
      final transactions = recentOrders.map((order) => _Transaction(
        id: order.orderNumber ?? order.id.toString().substring(0, order.id.toString().length > 8 ? 8 : null),
        date: order.createdAt ?? DateTime.now(),
        amount: order.total ?? 0,
        type: 'order',
        status: order.status == 'completed' || order.status == 'delivered' ? 'completed' : 'pending',
        customerName: order.customerName ?? 'Müşteri',
      )).toList();
      
      setState(() {
        _totalRevenue = revenue;
        _thisMonthRevenue = thisMonthRev;
        _platformCommission = commission;
        _netRevenue = net;
        _pendingPayout = net * 0.25; // Simulated pending payout
        _totalOrders = orderCount;
        _thisMonthOrders = (orderCount * 0.3).toInt();
        _monthlyRevenue = monthlyData;
        _weeklyRevenue = weeklyData;
        _recentTransactions = transactions;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('Finance load error: $e');
      setState(() => _isLoading = false);
    }
  }


  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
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
              Icon(LucideIcons.wallet, color: theme.primaryColor, size: 28),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Finans', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                  Text('Gelir ve gider takibi', style: theme.textTheme.bodySmall?.copyWith(color: theme.hintColor)),
                ],
              ),
              const Spacer(),
              // Period Selector
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'week', label: Text('Hafta', style: TextStyle(fontSize: 11))),
                  ButtonSegment(value: 'month', label: Text('Ay', style: TextStyle(fontSize: 11))),
                  ButtonSegment(value: 'year', label: Text('Yıl', style: TextStyle(fontSize: 11))),
                ],
                selected: {_selectedPeriod},
                onSelectionChanged: (s) => setState(() => _selectedPeriod = s.first),
                style: ButtonStyle(
                  visualDensity: VisualDensity.compact,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Summary Cards Row
          _buildSummaryCards(theme),
          const SizedBox(height: 24),

          // Main Content - Charts + Transactions
          ResponsiveTwoColumn(
            first: _buildRevenueChart(theme),
            second: _buildTransactionsCard(theme),
            firstFlex: 3,
            secondFlex: 2,
            spacing: 24,
          ),
          const SizedBox(height: 24),

          // Bottom Section - Budget Summary + Payout Schedule
          ResponsiveTwoColumn(
            first: _buildBudgetSummary(theme),
            second: _buildPayoutSchedule(theme),
            spacing: 24,
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(ThemeData theme) {
    return ResponsiveStatRow(
      spacing: 16,
      children: [
        SparklineCard(
          title: 'Brüt Gelir',
          value: '₺${_formatNumber(_totalRevenue)}',
          subtitle: 'Bu ay',
          data: _weeklyRevenue,
          color: AppColors.primary,
          changePercent: 12.7,
          icon: LucideIcons.trendingUp,
        ),
        SparklineCard(
          title: 'Komisyon',
          value: '-₺${_formatNumber(_platformCommission)}',
          subtitle: '%10',
          data: _weeklyRevenue.map((e) => e * 0.1).toList(),
          color: Colors.orange,
          icon: LucideIcons.percent,
        ),
        SparklineCard(
          title: 'Net Gelir',
          value: '₺${_formatNumber(_netRevenue)}',
          subtitle: 'Bu ay',
          data: _weeklyRevenue.map((e) => e * 0.9).toList(),
          color: Colors.green,
          changePercent: 8.2,
          icon: LucideIcons.wallet,
        ),
        SparklineCard(
          title: 'Bekleyen Ödeme',
          value: '₺${_formatNumber(_pendingPayout)}',
          subtitle: '15 Ocak',
          data: [],
          color: Colors.blue,
          icon: LucideIcons.clock,
        ),
      ],
    );
  }

  Widget _buildRevenueChart(ThemeData theme) {
    final labels = ['Oca', 'Şub', 'Mar', 'Nis', 'May', 'Haz', 'Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'];
    
    return ModernCard(
      header: Row(
        children: [
          const Icon(LucideIcons.barChart2, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          const Text('Gelir Trendi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const Spacer(),
          Text(
            'Toplam: ₺${_formatNumber(_monthlyRevenue.reduce((a, b) => a + b))}',
            style: TextStyle(fontSize: 12, color: theme.hintColor, fontWeight: FontWeight.w600),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: ModernBarChart(
        data: _monthlyRevenue,
        labels: labels,
        primaryColor: AppColors.primary,
        secondaryColor: const Color(0xFF6366F1),
        height: 220,
      ),
    );
  }

  Widget _buildTransactionsCard(ThemeData theme) {
    return ModernCard(
      header: Row(
        children: [
          const Icon(LucideIcons.arrowLeftRight, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          const Text('Son İşlemler', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const Spacer(),
          TextButton(
            onPressed: () {},
            child: const Text('Tümünü Gör', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
      padding: EdgeInsets.zero,
      child: Column(
        children: _recentTransactions.map((tx) => _buildTransactionItem(tx, theme)).toList(),
      ),
    );
  }

  Widget _buildTransactionItem(_Transaction tx, ThemeData theme) {
    final isPositive = tx.amount >= 0;
    final color = tx.type == 'payout' ? Colors.blue 
                : tx.type == 'commission' ? Colors.orange 
                : isPositive ? Colors.green : Colors.red;
    final icon = tx.type == 'payout' ? LucideIcons.arrowUpRight
               : tx.type == 'commission' ? LucideIcons.percent
               : LucideIcons.shoppingBag;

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
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(tx.customerName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                Text(tx.id, style: TextStyle(fontSize: 11, color: theme.hintColor)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${isPositive ? '+' : ''}₺${tx.amount.abs().toStringAsFixed(2)}',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: tx.status == 'completed' ? Colors.green.withOpacity(0.1) : Colors.amber.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  tx.status == 'completed' ? 'Tamamlandı' : 'Bekliyor',
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: tx.status == 'completed' ? Colors.green : Colors.amber.shade700,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBudgetSummary(ThemeData theme) {
    return ModernCard(
      header: Row(
        children: [
          const Icon(LucideIcons.pieChart, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          const Text('Bütçe Özeti', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildBudgetItem('Brüt Gelir', _totalRevenue, _totalRevenue, Colors.green, theme),
          const SizedBox(height: 12),
          _buildBudgetItem('Platform Komisyonu', _platformCommission, _totalRevenue * 0.15, Colors.orange, theme),
          const SizedBox(height: 12),
          _buildBudgetItem('Ödenen', _netRevenue * 0.75, _netRevenue, Colors.blue, theme),
          const SizedBox(height: 12),
          _buildBudgetItem('Bekleyen', _pendingPayout, _netRevenue, Colors.purple, theme),
        ],
      ),
    );
  }

  Widget _buildBudgetItem(String label, double value, double max, Color color, ThemeData theme) {
    final percent = max > 0 ? (value / max * 100).clamp(0, 100) : 0;
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(width: 8, height: 8, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(2))),
                const SizedBox(width: 8),
                Text(label, style: TextStyle(fontSize: 12, color: theme.hintColor)),
              ],
            ),
            Text('₺${_formatNumber(value)}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: percent / 100,
            backgroundColor: theme.dividerColor,
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 6,
          ),
        ),
      ],
    );
  }

  Widget _buildPayoutSchedule(ThemeData theme) {
    return ModernCard(
      header: Row(
        children: [
          const Icon(LucideIcons.calendar, size: 18, color: AppColors.primary),
          const SizedBox(width: 8),
          const Text('Ödeme Takvimi', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _buildPayoutItem('15 Ocak 2026', _pendingPayout, 'scheduled', theme),
          const SizedBox(height: 12),
          _buildPayoutItem('1 Ocak 2026', _netRevenue * 0.3, 'completed', theme),
          const SizedBox(height: 12),
          _buildPayoutItem('15 Aralık 2025', _netRevenue * 0.25, 'completed', theme),
        ],
      ),
    );
  }

  Widget _buildPayoutItem(String date, double amount, String status, ThemeData theme) {
    final isScheduled = status == 'scheduled';
    
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isScheduled ? AppColors.primary.withOpacity(0.05) : theme.cardColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: isScheduled ? AppColors.primary.withOpacity(0.2) : theme.dividerColor),
      ),
      child: Row(
        children: [
          Icon(
            isScheduled ? LucideIcons.clock : LucideIcons.checkCircle,
            size: 20,
            color: isScheduled ? AppColors.primary : Colors.green,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(date, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                Text(
                  isScheduled ? 'Planlandı' : 'Tamamlandı',
                  style: TextStyle(fontSize: 11, color: theme.hintColor),
                ),
              ],
            ),
          ),
          Text(
            '₺${_formatNumber(amount)}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isScheduled ? AppColors.primary : Colors.green,
            ),
          ),
        ],
      ),
    );
  }

  String _formatNumber(double value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}M';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(1)}K';
    return value.toStringAsFixed(0);
  }
}

class _Transaction {
  final String id;
  final DateTime date;
  final double amount;
  final String type; // 'order', 'commission', 'payout'
  final String status; // 'pending', 'completed'
  final String customerName;

  _Transaction({
    required this.id,
    required this.date,
    required this.amount,
    required this.type,
    required this.status,
    required this.customerName,
  });
}
