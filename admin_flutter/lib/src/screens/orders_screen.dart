import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/material.dart';

import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../theme/theme_provider.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../services/invoice_service.dart';
import '../widgets/data_grid.dart';
import 'order_detail_screen.dart';
import 'create_order_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _orderRepo = OrderRepository();
  
  List<Order> _orders = [];
  Map<String, int> _statusCounts = {};
  String? _selectedStatus;
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  int _pageSize = 10;
  String _searchQuery = '';
  Timer? _debounce;

  final _searchController = TextEditingController();
  RealtimeChannel? _ordersSubscription;
  
  // SPA State
  String? _selectedOrderId;
  
  // Services
  // final _receiptService = ReceiptService(); // Removed

  // Bulk Selection State
  final Set<String> _selectedIds = {};

  @override
  void initState() {
    super.initState();
    _loadOrders();
    _loadStatusCounts();
    _loadShippingCompanies();
    _subscribeToOrders();
  }

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }
  
  Future<void> _performBulkPrint() async {
    try {
      final selectedOrders = _orders.where((o) => _selectedIds.contains(o.id)).toList();
      if (selectedOrders.isEmpty) return;
      
      final invoiceService = InvoiceService();
      await invoiceService.printBulkInvoices(selectedOrders);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Fatura yazdırma işlemi başlatıldı'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Yazdırma Hatası: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _selectAll() {
    setState(() {
      if (_selectedIds.length == _orders.length) {
        _selectedIds.clear();
      } else {
        _selectedIds.addAll(_orders.map((o) => o.id));
      }
    });
  }

  Future<void> _performBulkStatusUpdate() async {
    String? newStatus;
    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${_selectedIds.length} Sipariş Durumu Güncelle'),
        content: StatefulBuilder(
          builder: (context, setState) => DropdownButton<String>(
            value: newStatus,
            hint: const Text('Yeni Durum Seç'),
            items: const [
              DropdownMenuItem(value: 'pending', child: Text('Beklemede')),
              DropdownMenuItem(value: 'confirmed', child: Text('Onaylandı')),
              DropdownMenuItem(value: 'processing', child: Text('Hazırlanıyor')),
              DropdownMenuItem(value: 'shipped', child: Text('Kargoda')),
              DropdownMenuItem(value: 'delivered', child: Text('Teslim Edildi')),
              DropdownMenuItem(value: 'completed', child: Text('Tamamlandı')),
              DropdownMenuItem(value: 'cancelled', child: Text('İptal')),
            ],
            onChanged: (val) => setState(() => newStatus = val),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
          ElevatedButton(
            onPressed: () async {
              if (newStatus != null) {
                Navigator.pop(context);
                await _bulkUpdateStatus(newStatus!);
              }
            },
            child: const Text('Güncelle'),
          ),
        ],
      ),
    );
  }

  Future<void> _bulkUpdateStatus(String status) async {
    // Optimistic Update? Too risky for bulk. API First.
    try {
      // Loop update for now (Supabase RPC would be better but simple loop is OK for < 100 items)
      // or "update orders set status = X where id in (...)"
      
      // Creating a simpler implementation:
       await Future.wait(_selectedIds.map((id) => _orderRepo.updateStatus(id, status)));
       
       if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('${_selectedIds.length} Sipariş güncellendi'), backgroundColor: Colors.green),
         );
       }
       _selectedIds.clear();
       _loadOrders();
       _loadStatusCounts();
    } catch (e) {
       if (mounted) {
         ScaffoldMessenger.of(context).showSnackBar(
           SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
         );
       }
    }
  }

  @override
  void dispose() {
    _ordersSubscription?.unsubscribe();
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _subscribeToOrders() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final storeId = userProvider.assignedStoreId;

    var channel = Supabase.instance.client.channel('public:orders');
    
    // Setup subscription with filter if storeId exists
    _ordersSubscription = channel.onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'orders',
          filter: storeId != null 
            ? PostgresChangeFilter(
                type: PostgresChangeFilterType.eq, 
                column: 'store_id', 
                value: storeId,
              ) 
            : null,
          callback: (payload) {
            if (!mounted) return;
            
            // Show notification based on event type
            if (payload.eventType == PostgresChangeEvent.insert) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Yeni sipariş alındı!'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 2),
                ),
              );
            }
            
            // Reload data
            _loadOrders();
            _loadStatusCounts();
          },
        )
        .subscribe();
  }

  Future<void> _loadOrders({bool loadMore = false}) async {
    if (loadMore) {
      setState(() => _isLoadingMore = true);
    } else {
      setState(() {
        _isLoading = true;
        _currentPage = 1;
        _hasMore = true;
      });
    }
    
    try {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final storeId = userProvider.assignedStoreId;

      final orders = await _orderRepo.getOrders(
        page: loadMore ? _currentPage + 1 : 1,
        limit: _pageSize,
        status: _selectedStatus,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        storeId: storeId,
      );
      
      setState(() {
        if (loadMore) {
          _orders.addAll(orders);
          _currentPage++;
        } else {
          _orders = orders;
        }
        _hasMore = orders.length >= _pageSize;
        _isLoading = false;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _isLoadingMore = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _loadStatusCounts() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final storeId = userProvider.assignedStoreId;
    
    final counts = await _orderRepo.getStatusCounts(storeId: storeId);
    setState(() => _statusCounts = counts);
  }

  Future<void> _updateOrderStatus(String orderId, String newStatus) async {
    // 1. Optimistic Update
    final orderIndex = _orders.indexWhere((o) => o.id == orderId);
    if (orderIndex == -1) return;
    
    final order = _orders[orderIndex];
    final oldStatus = order.status;

    // Skip if no change
    if (oldStatus == newStatus) return;

    setState(() {
      // Update Order Status
      order.status = newStatus;
      
      // Update Counts
      if (_statusCounts.containsKey(oldStatus)) {
        _statusCounts[oldStatus] = (_statusCounts[oldStatus]! - 1).clamp(0, 9999);
      }
      _statusCounts[newStatus] = (_statusCounts[newStatus] ?? 0) + 1;
    });

    try {
      // 2. Perform API Call
      await _orderRepo.updateStatus(orderId, newStatus);
      
      // 3. Trigger Push Notification via Webhook
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      try {
        await http.post(
          Uri.parse('https://hlwlikit.com/api/webhooks/order-update'),
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'order_id': orderId,
            'order_number': order.orderNumber,
            'customer_email': order.customerEmail,
            'new_status': newStatus,
            'store_id': userProvider.assignedStoreId,
            'tracking_number': order.trackingNumber,
          }),
        );
        print('[OrderUpdate] Push notification triggered');
      } catch (webhookErr) {
        print('[OrderUpdate] Webhook failed (non-critical): $webhookErr');
        // Non-blocking: order updated successfully even if push fails
      }
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Sipariş durumu güncellendi: ${_getStatusLabel(newStatus)}'),
            backgroundColor: Colors.green,
            duration: const Duration(milliseconds: 1000),
          ),
        );
      }
    } catch (e) {
      // 3. Revert on Error
      _loadOrders();
      _loadStatusCounts();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Hata: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }


  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending': return 'Beklemede';
      case 'confirmed': return 'Onaylandı';
      case 'processing': return 'Hazırlanıyor';
      case 'shipped': return 'Kargoda';
      case 'delivered': return 'Teslim Edildi';
      case 'completed': return 'Tamamlandı';
      case 'cancelled': return 'İptal';
      default: return status;
    }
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

  String _formatCurrency(double value) {
    return '₺${value.toStringAsFixed(2).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (m) => '${m[1]}.',
    )}';
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    if (_selectedOrderId != null) {
      return OrderDetailScreen(
        orderId: _selectedOrderId!,
        onStatusUpdate: _updateOrderStatus,
        onBack: () {
          setState(() {
            _selectedOrderId = null;
            _loadOrders();
          });
        },
      );
    }

    final isDesktop = MediaQuery.of(context).size.width >= 1000;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;
          final padding = isMobile ? 12.0 : 24.0;
          
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header & Stats
              Padding(
                padding: EdgeInsets.all(padding),
                child: Column(
                  children: [
                    // Header - Wrap on mobile
                    isMobile 
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('SİPARİŞ YÖNETİMİ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary)),
                            const Text('Siparişler', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                            const SizedBox(height: 12),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateOrderScreen()));
                                },
                                icon: const Icon(LucideIcons.plus, size: 16),
                                label: const Text('Yeni Sipariş', style: TextStyle(fontSize: 12)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                ),
                              ),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('SİPARİŞ YÖNETİMİ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary)),
                                const Text('Siparişler', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                              ],
                            ),
                            ElevatedButton.icon(
                              onPressed: () {
                                Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateOrderScreen()));
                              },
                              icon: const Icon(LucideIcons.plus, size: 18),
                              label: const Text('Yeni Sipariş'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ],
                        ),
                    SizedBox(height: isMobile ? 16 : 24),
                    // Status Filter Chips (Horizontal Scroll)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _buildFilterChip('Tümü', null, _statusCounts.values.fold(0, (a, b) => a + b)),
                          const SizedBox(width: 8),
                          _buildFilterChip('Beklemede', 'pending', _statusCounts['pending'] ?? 0),
                          const SizedBox(width: 8),
                          _buildFilterChip('Hazırlanıyor', 'processing', _statusCounts['processing'] ?? 0),
                          const SizedBox(width: 8),
                          _buildFilterChip('Kargoda', 'shipped', _statusCounts['shipped'] ?? 0),
                          const SizedBox(width: 8),
                          _buildFilterChip('Tamamlandı', 'completed', _statusCounts['completed'] ?? 0),
                          const SizedBox(width: 8),
                          _buildFilterChip('İptal', 'cancelled', _statusCounts['cancelled'] ?? 0),
                          const SizedBox(width: 8),
                          _buildFilterChip('İade', 'refunded', _statusCounts['refunded'] ?? 0),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

          
          // Bulk Action Bar (Overlay or Header)
          if (_selectedIds.isNotEmpty)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 24),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: AppColors.primary.withOpacity(0.2)),
              ),
              child: Row(
                children: [
                   Text('${_selectedIds.length} seçildi', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                   const Spacer(),
                   IconButton(
                     onPressed: _performBulkPrint, 
                     icon: const Icon(LucideIcons.printer, size: 18, color: AppColors.primary),
                     tooltip: 'Toplu Yazdır',
                   ),
                   IconButton(
                     onPressed: _performBulkDelete,
                     icon: const Icon(LucideIcons.trash2, size: 18, color: AppColors.rose),
                     tooltip: 'Seçilileri Sil',
                   ),
                   IconButton(
                     onPressed: _performBulkStatusUpdate,
                     icon: const Icon(LucideIcons.refreshCw, size: 18, color: AppColors.primary),
                     tooltip: 'Toplu Durum Güncelle',
                   ),
                   IconButton(
                     onPressed: () => setState(() => _selectedIds.clear()), 
                     icon: const Icon(LucideIcons.x, size: 18, color: AppColors.primary),
                     tooltip: 'Seçimi Temizle',
                   ),
                ],
              ),
            ),

          const SizedBox(height: 16),

          // Filters Row - Responsive padding
          Padding(
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: isMobile 
              ? TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Sipariş ara...',
                    prefixIcon: const Icon(LucideIcons.search, size: 18, color: AppColors.slate400),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.slate200),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(color: AppColors.slate200),
                    ),
                    contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                  ),
                  onChanged: (value) {
                    if (_debounce?.isActive ?? false) _debounce!.cancel();
                    _debounce = Timer(const Duration(milliseconds: 500), () {
                      setState(() {
                        _searchQuery = value;
                        _currentPage = 1;
                      });
                      _loadOrders();
                    });
                  },
                )
              : Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          hintText: 'Sipariş ara (No, Müşteri, Telefon)...',
                          prefixIcon: const Icon(LucideIcons.search, size: 20, color: AppColors.slate400),
                          filled: true,
                          fillColor: Colors.white,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: AppColors.slate200),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: AppColors.slate200),
                          ),
                          contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 12),
                        ),
                        onChanged: (value) {
                          if (_debounce?.isActive ?? false) _debounce!.cancel();
                          _debounce = Timer(const Duration(milliseconds: 500), () {
                            setState(() {
                              _searchQuery = value;
                              _currentPage = 1;
                            });
                            _loadOrders();
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Container(
                      width: 100,
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.slate200),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _pageSize,
                          isExpanded: true,
                          items: const [
                            DropdownMenuItem(value: 10, child: Text('10 / sf')),
                            DropdownMenuItem(value: 20, child: Text('20 / sf')),
                            DropdownMenuItem(value: 50, child: Text('50 / sf')),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() {
                                _pageSize = value;
                                _currentPage = 1;
                              });
                              _loadOrders();
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
          ),
          
          const SizedBox(height: 16),

          // Content - Use isMobile from LayoutBuilder
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _orders.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(LucideIcons.inbox, size: 64, color: AppColors.slate300),
                            const SizedBox(height: 16),
                            const Text('Sipariş bulunamadı', style: TextStyle(color: AppColors.slate500)),
                          ],
                        ),
                      )
                    : isMobile 
                        ? _buildMobileList()
                        : _buildDesktopTable(),
          ),
          
          // Pagination - Enable for Desktop AND Mobile
          if (_hasMore)
             Padding(
               padding: EdgeInsets.all(padding),
               child: Center(
                 child: OutlinedButton(
                   onPressed: () => _loadOrders(loadMore: true),
                   child: _isLoadingMore ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Daha Fazla Yükle'),
                 ),
               ),
             ),
        ],
      );
        },
      ),
    );
  }

  
  Future<void> _performBulkDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${_selectedIds.length} Siparişi Sil'),
        content: const Text('Seçili siparişleri silmek istediğinize emin misiniz? Bu işlem geri alınamaz.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          TextButton(
             onPressed: () => Navigator.pop(context, true), 
             style: TextButton.styleFrom(foregroundColor: Colors.red),
             child: const Text('SİL'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await Future.wait(_selectedIds.map((id) => _orderRepo.deleteOrder(id)));
        
        if (mounted) {
           ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Siparişler silindi'), backgroundColor: Colors.green));
           setState(() => _selectedIds.clear());
           _loadOrders();
           _loadStatusCounts();
        }
      } catch (e) {
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red));
      }
    }
  }

  Widget _buildDesktopTable() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
      child: DataGrid(
          columns: [
            DataGridColumn(
              labelWidget: Center(
                child: Checkbox(
                  value: _orders.isNotEmpty && _selectedIds.length == _orders.length,
                  onChanged: (_) => _selectAll(),
                  activeColor: AppColors.primary,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                ),
              ), 
              width: const FlexColumnWidth(0.5),
              align: TextAlign.center,
            ),
            const DataGridColumn(label: 'SİPARİŞ NO', width: FlexColumnWidth(1.2)),
            const DataGridColumn(label: 'MÜŞTERİ', width: FlexColumnWidth(2)),
            const DataGridColumn(label: 'TUTAR', width: FlexColumnWidth(1.5), align: TextAlign.right),
            const DataGridColumn(label: 'DURUM', width: FlexColumnWidth(1.5), align: TextAlign.center),
            const DataGridColumn(label: 'TARİH', width: FlexColumnWidth(1.5), align: TextAlign.right),
            const DataGridColumn(label: 'İŞLEMLER', width: FlexColumnWidth(2), align: TextAlign.right),
          ],
          rows: _orders.map((order) {
            final isSelected = _selectedIds.contains(order.id);
            return DataGridRow(
              selected: isSelected,
              onTap: () {
                 setState(() {
                  _selectedOrderId = order.id;
                });
              },
              cells: [
                // Checkbox
                Center(
                  child: Checkbox(
                    value: isSelected,
                    onChanged: (_) => _toggleSelection(order.id),
                    activeColor: AppColors.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
                  ),
                ),
                // Order No
                Text(
                  '#${order.orderNumber}', 
                  style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'monospace'),
                ),
                // Customer
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(order.customerName, style: const TextStyle(fontWeight: FontWeight.w500)),
                    if (order.customerPhone.isNotEmpty)
                       Text(order.customerPhone, style: const TextStyle(fontSize: 11, color: AppColors.slate400)),
                  ],
                ),
                // Total
                Text(
                  _formatCurrency(order.total), 
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                // Status
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(order.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: _getStatusColor(order.status).withOpacity(0.2)),
                  ),
                  child: Text(
                    _getStatusLabel(order.status),
                    style: TextStyle(
                      color: _getStatusColor(order.status), 
                      fontSize: 11, 
                      fontWeight: FontWeight.w600
                    ),
                  ),
                ),
                // Date
                Text(
                  _formatDate(order.createdAt).split(' ')[0], // Date only
                  style: const TextStyle(color: AppColors.slate500, fontSize: 13),
                ),
                 // Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                     IconButton(
                       icon: const Icon(LucideIcons.truck, size: 16, color: AppColors.slate400),
                       onPressed: () => _showShippingDialog(order),
                       tooltip: 'Kargola',
                     ),
                     IconButton(
                       icon: const Icon(LucideIcons.printer, size: 16, color: AppColors.slate400),
                       onPressed: () {
                         // Stop propagation?? Well, row tap opens detail. This is fine.
                         InvoiceService().printInvoice(order);
                       },
                       tooltip: 'Yazdır',
                     ),
                     Icon(LucideIcons.chevronRight, size: 16, color: AppColors.slate300),
                     IconButton(
                       icon: const Icon(LucideIcons.trash2, size: 16, color: AppColors.rose),
                       onPressed: () => _confirmDelete(order),
                       tooltip: 'Sil',
                     ),
                  ],
                ),
              ],
            );
          }).toList(),
        ),
    );
  }

  Widget _buildMobileList() {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      itemCount: _orders.length + (_hasMore ? 1 : 0),
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index == _orders.length) {
            return const SizedBox.shrink(); // Loader handled in main build
        }
        return _buildOrderCard(_orders[index]); // Reuse existing card for mobile
      },
    );
  }

  Widget _buildFilterChip(String label, String? status, int count) {
    final isSelected = _selectedStatus == status;
    return FilterChip(
      label: Text('$label ($count)'),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedStatus = selected ? status : null;
          _currentPage = 1;
        });
        _loadOrders();
      },
      backgroundColor: Colors.white,
      selectedColor: AppColors.primary.withOpacity(0.1),
      checkmarkColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : AppColors.slate600,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
        fontSize: 13,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? AppColors.primary.withOpacity(0.2) : AppColors.slate200,
        ),
      ),
      elevation: 0,
       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _buildOrderCard(Order order) {
    // Legacy card for mobile, updated efficiently
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.slate200),
      ),
      child: InkWell(
        onTap: () {
           setState(() => _selectedOrderId = order.id);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
               children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                       Text('#${order.orderNumber}', style: const TextStyle(fontWeight: FontWeight.bold)),
                       Text(_formatCurrency(order.total), style: const TextStyle(fontWeight: FontWeight.bold)),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: _getStatusColor(order.status).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _getStatusLabel(order.status),
                          style: TextStyle(color: _getStatusColor(order.status), fontSize: 12, fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(order.customerName, style: const TextStyle(fontSize: 13, color: AppColors.slate500)),
                      const Spacer(),
                      Text(_formatDate(order.createdAt).split(' ')[0], style: const TextStyle(fontSize: 12, color: AppColors.slate400)),
                    ],
                  ),
               ],
            ),
        ),
      ),
    );
  }

  final _shippingRepo = ShippingRepository();
  List<ShippingCompany> _shippingCompanies = [];

  Future<void> _loadShippingCompanies() async {
    try {
      final companies = await _shippingRepo.getCompanies();
      setState(() => _shippingCompanies = companies);
    } catch (e) {
      // Table might not exist yet if user hasn't run SQL
      print('Could not load shipping companies: $e');
    }
  }

  Future<void> _confirmDelete(Order order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Siparişi Sil'),
        content: Text('#${order.orderNumber} numaralı siparişi silmek istediğinize emin misiniz? Bu işlem geri alınamaz.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('İptal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _orderRepo.deleteOrder(order.id);
        setState(() {
          _orders.removeWhere((o) => o.id == order.id);
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Sipariş silindi'), backgroundColor: Colors.green),
          );
        }
        _loadStatusCounts();
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
  }

  Future<void> _showShippingDialog(Order order) async {
    final trackingController = TextEditingController(text: order.trackingNumber);
    String selectedCompany = order.shippingCompany ?? (_shippingCompanies.isNotEmpty ? _shippingCompanies.first.name : '');

    // Ensure selected company is in list logic could be added here, but Dropdown handles value updates usually
    // If current company isn't in list (e.g. legacy or deleted), we might need to handle it or show as custom

    await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kargo Bilgisi Gir'),
        content: StatefulBuilder(
          builder: (context, setState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
               if (_shippingCompanies.isNotEmpty)
                 DropdownButtonFormField<String>(
                   value: _shippingCompanies.any((c) => c.name == selectedCompany) ? selectedCompany : null,
                   decoration: const InputDecoration(
                     labelText: 'Kargo Firması',
                     border: OutlineInputBorder(),
                   ),
                   items: _shippingCompanies.map((c) => DropdownMenuItem(
                     value: c.name,
                     child: Text(c.name),
                   )).toList(),
                   onChanged: (value) {
                     if (value != null) {
                       setState(() => selectedCompany = value);
                     }
                   },
                 )
               else
                 TextField(
                   controller: TextEditingController(text: selectedCompany),
                   decoration: const InputDecoration(
                      labelText: 'Kargo Firması (Manuel)',
                      hintText: 'Kargo firmaları ayarlanmamış',
                      border: OutlineInputBorder(),
                   ),
                   onChanged: (val) => selectedCompany = val,
                 ),
              const SizedBox(height: 16),
              TextField(
                controller: trackingController,
                decoration: const InputDecoration(
                  labelText: 'Takip Numarası',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (trackingController.text.isNotEmpty) {
                Navigator.pop(context);
                try {
                  await _orderRepo.updateShipping(
                    order.id, 
                    selectedCompany, 
                    trackingController.text
                  );
                  _showSuccess('Kargo bilgisi kaydedildi ve sipariş kargolandı olarak işaretlendi.');
                  _updateOrderStatus(order.id, 'shipped');
                } catch (e) {
                  _showError('Kargo bilgisi kaydedilemedi: $e');
                }
              }
            },
            child: const Text('Kaydet ve Kargola'),
          ),
        ],
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.green),
    );
  }
  
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: Colors.red),
    );
  }
}


