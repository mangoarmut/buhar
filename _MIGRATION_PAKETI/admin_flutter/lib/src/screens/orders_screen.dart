import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';

import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../theme/theme_provider.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../services/invoice_service.dart';
import '../widgets/widgets.dart'; // Ensure AdminListTile is handled or removed
import '../widgets/order_table_view.dart';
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

  Future<void> _performBulkDelete() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    
    // CRITICAL: Only Super Admin can delete orders
    if (!userProvider.isSuperAdmin) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ Yetkisiz İşlem: Siparişleri sadece Süper Yönetici silebilir!'), 
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⚠️ Dikkat!'),
        content: Text('${_selectedIds.length} adet siparişi silmek istediğinize emin misiniz? Bu işlem geri alınamaz ve tüm ilişkili veriler (fatura, kargo vb.) silinir.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white),
            child: const Text('Evet, Sil'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await Future.wait(_selectedIds.map((id) => _orderRepo.deleteOrder(id)));
        
        setState(() => _selectedIds.clear());
        _loadOrders();
        _loadStatusCounts();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Siparişler başarıyla silindi'), backgroundColor: Colors.green),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Silme Hatası: $e'), backgroundColor: Colors.red),
          );
        }
      }
    }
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
    try {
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
    final storeId = userProvider.currentStoreId;

    var channel = Supabase.instance.client.channel('public:orders');
    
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
            
            if (payload.eventType == PostgresChangeEvent.insert) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Yeni sipariş alındı!'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 2),
                ),
              );
            }
            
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
      final storeId = userProvider.currentStoreId;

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
    final storeId = userProvider.currentStoreId;
    
    final counts = await _orderRepo.getStatusCounts(storeId: storeId);
    setState(() => _statusCounts = counts);
  }

  Future<void> _updateOrderStatus(String orderId, String newStatus) async {
    final orderIndex = _orders.indexWhere((o) => o.id == orderId);
    if (orderIndex == -1) return;
    
    final order = _orders[orderIndex];
    final oldStatus = order.status;

    if (oldStatus == newStatus) return;

    setState(() {
      order.status = newStatus;
      if (_statusCounts.containsKey(oldStatus)) {
        _statusCounts[oldStatus] = (_statusCounts[oldStatus]! - 1).clamp(0, 9999);
      }
      _statusCounts[newStatus] = (_statusCounts[newStatus] ?? 0) + 1;
    });

    try {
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

  final _shippingRepo = ShippingRepository();
  List<ShippingCompany> _shippingCompanies = [];

  Future<void> _loadShippingCompanies() async {
    try {
      final companies = await _shippingRepo.getCompanies();
      setState(() => _shippingCompanies = companies);
    } catch (_) {}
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

    final theme = Theme.of(context);

    // Responsive breakpoints logic is now handled by OrderTableView
    
    return Scaffold(
      backgroundColor: Colors.transparent, // Allow layout background to show
      body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. HEADER
              Container(
                height: 64,
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                decoration: BoxDecoration(
                  color: theme.scaffoldBackgroundColor,
                  border: Border(bottom: BorderSide(color: theme.dividerColor)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('SİPARİŞ YÖNETİMİ', 
                             style: theme.textTheme.labelSmall?.copyWith(color: theme.primaryColor, fontWeight: FontWeight.bold)),
                        Text('Siparişler', style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Row(
                      children: [
                        // Search
                        SizedBox(
                          width: 250,
                          child: TextField(
                            controller: _searchController,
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
                            decoration: InputDecoration(
                              hintText: 'Sipariş ara...',
                              hintStyle: theme.textTheme.bodyMedium?.copyWith(color: theme.hintColor),
                              prefixIcon: Icon(LucideIcons.search, size: 18, color: theme.hintColor),
                              suffixIcon: _searchController.text.isNotEmpty
                                  ? IconButton(
                                      icon: Icon(LucideIcons.x, size: 16, color: theme.hintColor),
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _searchQuery = '');
                                        _loadOrders();
                                      },
                                    )
                                  : null,
                              filled: true,
                              fillColor: theme.cardColor,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: theme.dividerColor),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: theme.dividerColor),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(8),
                                borderSide: BorderSide(color: theme.primaryColor),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // New Order
                        ElevatedButton.icon(
                          onPressed: () {
                            Navigator.push(context, MaterialPageRoute(builder: (_) => const CreateOrderScreen()));
                          },
                          icon: const Icon(LucideIcons.plus, size: 18),
                          label: const Text('Yeni Sipariş'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.primaryColor,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            textStyle: theme.textTheme.labelLarge,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // 2. STATUS FILTERS
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                child: SingleChildScrollView(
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
                    ],
                  ),
                ),
              ),

              // 3. BULK ACTIONS
              if (_selectedIds.isNotEmpty)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 0),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: theme.primaryColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.primaryColor.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                       Text('${_selectedIds.length} seçildi', style: theme.textTheme.labelLarge?.copyWith(color: theme.primaryColor)),
                       const Spacer(),
                       IconButton(
                         onPressed: _performBulkPrint, 
                         icon: Icon(LucideIcons.printer, size: 18, color: theme.primaryColor),
                         tooltip: 'Toplu Yazdır',
                       ),
                       IconButton(
                         onPressed: _performBulkDelete,
                         icon: const Icon(LucideIcons.trash2, size: 18, color: AppColors.rose),
                         tooltip: 'Seçilileri Sil',
                       ),
                       IconButton(
                         onPressed: _performBulkStatusUpdate,
                         icon: Icon(LucideIcons.refreshCw, size: 18, color: theme.primaryColor),
                         tooltip: 'Toplu Durum Güncelle',
                       ),
                       IconButton(
                         onPressed: () => setState(() => _selectedIds.clear()), 
                         icon: Icon(LucideIcons.x, size: 18, color: theme.primaryColor),
                         tooltip: 'Seçimi Temizle',
                       ),
                    ],
                  ),
                ),

              const SizedBox(height: 12),

              // 4. CONTENT
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _orders.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(LucideIcons.inbox, size: 64, color: theme.hintColor.withOpacity(0.3)),
                                const SizedBox(height: 16),
                                Text('Sipariş bulunamadı', style: theme.textTheme.bodyLarge?.copyWith(color: theme.hintColor)),
                              ],
                            ),
                          )
                        : OrderTableView(
                            orders: _orders,
                            selectedIds: _selectedIds,
                            onToggleSelection: _toggleSelection,
                            onSelectAll: _selectAll,
                            onSelectOrder: (order) {
                               setState(() => _selectedOrderId = order.id);
                            },
                            onPrint: (order) => InvoiceService().printInvoice(order),
                          ),
              ),

              // 5. PAGINATION
               Container(
                 padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                 decoration: BoxDecoration(
                   color: theme.cardColor,
                   border: Border(top: BorderSide(color: theme.dividerColor)),
                 ),
                 child: Row(
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                     DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: _pageSize,
                          dropdownColor: theme.cardColor,
                          style: theme.textTheme.bodyMedium,
                          items: const [
                            DropdownMenuItem(value: 10, child: Text('10 / sayfa')),
                            DropdownMenuItem(value: 20, child: Text('20 / sayfa')),
                            DropdownMenuItem(value: 50, child: Text('50 / sayfa')),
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
                     
                     Row(
                       children: [
                         Text(
                           'Sayfa $_currentPage',
                           style: theme.textTheme.labelMedium?.copyWith(fontWeight: FontWeight.bold),
                         ),
                         const SizedBox(width: 16),
                         IconButton(
                           icon: const Icon(LucideIcons.chevronLeft),
                           onPressed: _currentPage > 1 
                               ? () {
                                   setState(() => _currentPage--);
                                   _loadOrders();
                                 } 
                               : null,
                         ),
                         IconButton(
                           icon: const Icon(LucideIcons.chevronRight),
                           onPressed: _hasMore 
                               ? () {
                                   setState(() => _currentPage++);
                                   _loadOrders();
                                 } 
                               : null, 
                         ),
                       ],
                     ),
                   ],
                 ),
               ),
            ],
      ),
    );
  }

  Widget _buildFilterChip(String label, String? status, int count) {
    final theme = Theme.of(context);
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
      backgroundColor: theme.cardColor,
      selectedColor: theme.primaryColor.withOpacity(0.1),
      checkmarkColor: theme.primaryColor,
      labelStyle: theme.textTheme.labelMedium?.copyWith(
        color: isSelected ? theme.primaryColor : theme.textTheme.bodyMedium?.color,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(
          color: isSelected ? theme.primaryColor.withOpacity(0.2) : theme.dividerColor,
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      elevation: 0,
       showCheckmark: false,
    );
  }
}
