import 'dart:async';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../theme/theme_provider.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../services/receipt_service.dart';
import 'order_detail_screen.dart';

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
  final _receiptService = ReceiptService();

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
      
      await _receiptService.printBulkReceipts(selectedOrders);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Yazdırma işlemi başlatıldı'), backgroundColor: Colors.green),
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
    _ordersSubscription = Supabase.instance.client
        .channel('public:orders')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'orders',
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
      final orders = await _orderRepo.getOrders(
        page: loadMore ? _currentPage + 1 : 1,
        limit: _pageSize,
        status: _selectedStatus,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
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
    final counts = await _orderRepo.getStatusCounts();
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
            _loadOrders(); // Refresh list on return
          });
        },
      );
    }

    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header


          // Bulk Action Bar
          if (_selectedIds.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              color: AppColors.primary.withOpacity(0.1),
              child: Row(
                children: [
                   Text('${_selectedIds.length} sipariş seçildi', style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.primary)),
                   const Spacer(),
                   // Print Button 
                   OutlinedButton.icon(
                     onPressed: _performBulkPrint, 
                     icon: const Icon(LucideIcons.printer, size: 16),
                     label: const Text('Yazdır'),
                     style: OutlinedButton.styleFrom(backgroundColor: Colors.white),
                   ),
                   const SizedBox(width: 8),
                   ElevatedButton.icon(
                     onPressed: _performBulkStatusUpdate,
                     icon: const Icon(LucideIcons.refreshCw, size: 16),
                     label: const Text('Durum Güncelle'),
                     style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
                   ),
                   const SizedBox(width: 8),
                   TextButton(onPressed: () => setState(() => _selectedIds.clear()), child: const Text('İptal')),
                ],
              ),
            ),

          // Search & Page Size
          if (_selectedIds.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Row(
              children: [
                // Select All Checkbox
                SizedBox(
                   width: 40,
                   child: Checkbox(
                     value: _selectedIds.isNotEmpty && _selectedIds.length == _orders.length,
                     onChanged: (_) => _selectAll(),
                     activeColor: AppColors.primary,
                   ),
                ),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      hintText: 'Sipariş ara (No veya Müşteri)...',
                      prefixIcon: Icon(LucideIcons.search, size: 20, color: Colors.grey),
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
                  child: DropdownButtonFormField<int>(
                    value: _pageSize,
                    decoration: const InputDecoration(
                      labelText: 'Adet',
                      contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 14),
                    ),
                    items: const [
                      DropdownMenuItem(value: 10, child: Text('10')),
                      DropdownMenuItem(value: 20, child: Text('20')),
                      DropdownMenuItem(value: 50, child: Text('50')),
                      DropdownMenuItem(value: 100, child: Text('100')),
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
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Status Filter Chips
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 32),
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
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Orders List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _orders.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(LucideIcons.inbox, size: 64, color: Colors.grey.shade300),
                            const SizedBox(height: 16),
                            Text('Sipariş bulunamadı', style: TextStyle(color: Colors.grey.shade500)),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: () => _loadOrders(),
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 8),
                          itemCount: _orders.length + (_hasMore ? 1 : 0),
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            if (index == _orders.length) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 16),
                                child: Center(
                                  child: _isLoadingMore
                                      ? const CircularProgressIndicator()
                                      : OutlinedButton.icon(
                                          onPressed: () => _loadOrders(loadMore: true),
                                          icon: const Icon(LucideIcons.chevronsDown, size: 16),
                                          label: const Text('Daha Fazla Yükle'),
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                          ),
                                        ),
                                ),
                              );
                            }
                            return _buildOrderCard(_orders[index]);
                          },
                        ),
                      ),
          ),
        ],
      ),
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
      backgroundColor: Theme.of(context).cardTheme.color,
      selectedColor: AppColors.primary.withOpacity(0.1),
      checkmarkColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : Colors.grey.shade600,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(
          color: isSelected ? AppColors.primary.withOpacity(0.2) : Theme.of(context).dividerColor,
        ),
      ),
      elevation: 0,
       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    );
  }

  Widget _buildOrderCard(Order order) {
    final isMobile = MediaQuery.of(context).size.width < 800;
    
    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Theme.of(context).dividerColor),
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          childrenPadding: const EdgeInsets.all(20),
          // HEADER
          title: isMobile 
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   Row(
                     children: [
                       Checkbox(
                          value: _selectedIds.contains(order.id),
                          onChanged: (val) => _toggleSelection(order.id),
                          activeColor: AppColors.primary,
                        ),
                       Expanded(
                         child: Text('#${order.orderNumber}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                       ),
                       Text(
                          _formatDate(order.createdAt),
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                        ),
                     ],
                   ),
                   Padding(
                     padding: const EdgeInsets.only(left: 48), // Align with text after checkbox
                     child: Column(
                       crossAxisAlignment: CrossAxisAlignment.start,
                       children: [
                         Text(order.customerName, style: const TextStyle(fontSize: 14)),
                         const SizedBox(height: 8),
                         Row(
                           mainAxisAlignment: MainAxisAlignment.spaceBetween,
                           children: [
                             Text(_formatCurrency(order.total), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                             Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: _getStatusColor(order.status).withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  _getStatusLabel(order.status),
                                  style: TextStyle(color: _getStatusColor(order.status), fontSize: 12, fontWeight: FontWeight.bold),
                                ),
                              ),
                           ],
                         ),
                       ],
                     ),
                   ),
                ],
              )
            : Row(
            children: [
              Checkbox(
                value: _selectedIds.contains(order.id),
                onChanged: (val) => _toggleSelection(order.id),
                activeColor: AppColors.primary,
              ),
              Expanded(
                flex: 2,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('#${order.orderNumber}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(height: 4),
                    Text(order.customerName, style: TextStyle(color: Theme.of(context).textTheme.bodySmall?.color, fontSize: 13)),
                  ],
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(_formatCurrency(order.total), style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              Expanded(
                flex: 1,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(order.status).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    _getStatusLabel(order.status),
                    textAlign: TextAlign.center,
                    style: TextStyle(color: _getStatusColor(order.status), fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(
                  _formatDate(order.createdAt),
                  style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
                  textAlign: TextAlign.end,
                ),
              ),
            ],
          ),
          // Expanded Content
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Divider(),
                const SizedBox(height: 16),
                
                // 1. Order Items Table
                const Text('Sipariş Ürünleri', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                _buildOrderItemsTable(order),
                
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 24),
                
                // 2. Info Columns (Customer, Address, Summary)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Customer Info
                    Expanded(child: _buildInfoColumn('Müşteri Bilgileri', [
                      order.customerName,
                      order.customerEmail,
                      order.customerPhone,
                    ])),
                    // Shipping Address
                    Expanded(child: _buildInfoColumn('Teslimat Adresi', [
                      _formatAddress(order.shippingAddress),
                    ])),
                    // Order Summary
                    Expanded(child: _buildSummaryColumn(order)),
                  ],
                ),
                
                const SizedBox(height: 24),
                
                // 3. Status Action Bar
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Theme.of(context).dividerColor),
                  ),
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 12,
                    children: [
                      // Status Dropdown
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text('Durumu Güncelle: ', style: TextStyle(fontWeight: FontWeight.w500)),
                          const SizedBox(width: 12),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            decoration: BoxDecoration(
                              color: Theme.of(context).cardTheme.color,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Theme.of(context).dividerColor),
                            ),
                            child: DropdownButton<String>(
                              value: order.status,
                              underline: const SizedBox(),
                              items: const [
                                DropdownMenuItem(value: 'pending', child: Text('Beklemede')),
                                DropdownMenuItem(value: 'confirmed', child: Text('Onaylandı')),
                                DropdownMenuItem(value: 'processing', child: Text('Hazırlanıyor')),
                                DropdownMenuItem(value: 'shipped', child: Text('Kargoda')),
                                DropdownMenuItem(value: 'delivered', child: Text('Teslim Edildi')),
                                DropdownMenuItem(value: 'completed', child: Text('Tamamlandı')),
                                DropdownMenuItem(value: 'cancelled', child: Text('İptal')),
                                DropdownMenuItem(value: 'refunded', child: Text('İade')),
                              ],
                              onChanged: (val) {
                                if (val != null) _updateOrderStatus(order.id, val);
                              },
                            ),
                          ),
                        ],
                      ),
                      
                      // Actions
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Print Button
                          IconButton(
                            onPressed: () => _receiptService.printOrderReceipt(order),
                            icon: const Icon(LucideIcons.printer, size: 18),
                            tooltip: 'Fiş Yazdır',
                          ),
                          if (order.status != 'cancelled' && order.status != 'completed')
                          ElevatedButton.icon(
                            onPressed: () {
                              _showShippingDialog(order);
                            },
                            icon: const Icon(LucideIcons.truck, size: 16),
                            label: const Text('Kargo Gir'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.black87,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                            ),
                          ),
                          const SizedBox(width: 12),
                          OutlinedButton.icon(
                            onPressed: () {
                              setState(() {
                                _selectedOrderId = order.id;
                              });
                            },
                            icon: const Icon(LucideIcons.eye, size: 16),
                            label: const Text('Detaylı Görüntüle'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ],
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

  Widget _buildOrderItemsTable(Order order) {
    if (order.items == null || order.items!.isEmpty) {
      return const Text('Ürün bulunamadı', style: TextStyle(fontStyle: FontStyle.italic));
    }
    
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: Table(
        columnWidths: const {
          0: FlexColumnWidth(3), // Product
          1: FlexColumnWidth(1), // Quantity
          2: FlexColumnWidth(1), // Unit Price
          3: FlexColumnWidth(1), // Total
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        children: [
          // Header
          TableRow(
            decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor))),
            children: [
              _buildTableHeader('ÜRÜN'),
              _buildTableHeader('ADET', align: TextAlign.center),
              _buildTableHeader('BİRİM FİYAT', align: TextAlign.right),
              _buildTableHeader('TOPLAM', align: TextAlign.right),
            ],
          ),
          // Rows
          ...order.items!.map((item) => TableRow(
            children: [
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.productName, style: const TextStyle(fontWeight: FontWeight.w500)),
                    if (item.variantName != null)
                      Text(item.variantName!, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text('${item.quantity}', textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_formatCurrency(item.unitPrice), textAlign: TextAlign.right),
              ),
              Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_formatCurrency(item.totalPrice), textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ],
          )).toList(),
        ],
      ),
    );
  }

  Widget _buildTableHeader(String text, {TextAlign align = TextAlign.left}) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Text(text, textAlign: align, style: TextStyle(color: Colors.grey.shade500, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildInfoColumn(String title, List<String?> lines) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(LucideIcons.user, size: 14, color: Colors.grey.shade400),
            const SizedBox(width: 8),
            Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 12),
        ...lines.map((line) => line != null && line.isNotEmpty 
            ? Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(line, style: TextStyle(color: Colors.grey.shade700, fontSize: 13))) 
            : const SizedBox.shrink()),
      ],
    );
  }

  Widget _buildSummaryColumn(Order order) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
         Row(
          children: [
            Icon(LucideIcons.receipt, size: 14, color: Colors.grey.shade400),
            const SizedBox(width: 8),
            const Text('Sipariş Özeti', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ],
        ),
        const SizedBox(height: 12),
        _buildSummaryRow('Ara Toplam:', _formatCurrency(order.subtotal)),
        if (order.shippingCost > 0) _buildSummaryRow('Kargo:', _formatCurrency(order.shippingCost)),
        if (order.discountAmount > 0) _buildSummaryRow('İndirim:', '-${_formatCurrency(order.discountAmount)}', color: Colors.green),
        const SizedBox(height: 8),
        _buildSummaryRow('Toplam:', _formatCurrency(order.total), isBold: true),
      ],
    );
  }

  Widget _buildSummaryRow(String label, String value, {bool isBold = false, Color? color}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(value, style: TextStyle(color: color ?? Colors.black87, fontSize: 13, fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
        ],
      ),
    );
  }

  String _formatAddress(Map<String, dynamic> addr) {
    final parts = <String>[];
    if (addr['address_line'] != null) parts.add(addr['address_line']);
    if (addr['district'] != null && addr['city'] != null) parts.add('${addr['district']} / ${addr['city']}');
    return parts.join('\n');
  }
}
