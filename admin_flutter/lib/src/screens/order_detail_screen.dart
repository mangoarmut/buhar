import 'package:flutter/material.dart';
import 'dart:ui';
import 'dart:convert'; // Added for JSON decode
import '../theme/app_colors.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart'; 
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../services/notification_service.dart';
import '../services/invoice_service.dart';
import '../widgets/admin_layout.dart';
import '../theme/theme_provider.dart';
import 'dashboard_screen.dart';
import '../models/order.dart'; // Explicit import if models.dart fails? But models.dart export order.dart
import '../models/order_item.dart'; // Explicit import to be safe

class OrderDetailScreen extends StatefulWidget {
  final String orderId;
  final Function(String orderId, String newStatus)? onStatusUpdate;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
    required this.onBack,
    this.onStatusUpdate,
  });

  final VoidCallback onBack;

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final _orderRepo = OrderRepository();
  final _customerRepo = CustomerRepository();
  final _shippingRepo = ShippingRepository();
  final _notificationService = NotificationService();
  
  ShopOrder? _order;
  Customer? _customer;
  List<ShippingCompany> _shippingCompanies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrder();
    _loadShippingCompanies();
  }

  List<ShopOrder> _customerHistory = [];

  Future<void> _loadOrder() async {
    setState(() => _isLoading = true);
    final order = await _orderRepo.getById(widget.orderId);
    
    Customer? customer;
    List<ShopOrder> history = [];

    /*
    if (order != null && order.userId != null) {
      try {
        customer = await _customerRepo.getById(order.userId!);
        // Load last 5 orders for this customer (excluding current one ideally, but showing all is fine for context)
        history = await _orderRepo.getOrders(userId: order.userId, limit: 5, orderBy: 'created_at', ascending: false);
      } catch (_) {
        // Silent fail
      }
    }
    */

    if (mounted) {
      setState(() {
        _order = order;
        _customer = customer;
        _customerHistory = history;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadShippingCompanies() async {
    try {
      final companies = await _shippingRepo.getCompanies();
      setState(() => _shippingCompanies = companies);
    } catch (_) {}
  }

  Future<void> _updateStatus(String newStatus) async {
    print('Updating Status to: $newStatus');
    await _orderRepo.updateStatus(widget.orderId, newStatus);
    widget.onStatusUpdate?.call(widget.orderId, newStatus);
    await _loadOrder(); // Wait for reload
    
    // Status enum check for label
    OrderStatus? statusEnum;
    try {
       statusEnum = OrderStatus.values.byName(newStatus);
    } catch (_) {}

    if (mounted && statusEnum != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Durum güncellendi: ${_getStatusLabel(statusEnum)}'), backgroundColor: Colors.green),
      );
    }
  }

  Future<void> _showShippingDialog() async {
    if (_order == null) return;
    
    final trackingController = TextEditingController(text: _order!.trackingNumber);
    String selectedCompany = _order!.shippingCompany ?? (_shippingCompanies.isNotEmpty ? _shippingCompanies.first.name : '');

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
                     if (value != null) setState(() => selectedCompany = value);
                   },
                 )
               else
                 TextField(
                   controller: TextEditingController(text: selectedCompany),
                   decoration: const InputDecoration(labelText: 'Kargo Firması (Manuel)', border: OutlineInputBorder()),
                   onChanged: (val) => selectedCompany = val,
                 ),
              const SizedBox(height: 16),
              TextField(
                controller: trackingController,
                decoration: const InputDecoration(labelText: 'Takip Numarası', border: OutlineInputBorder()),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
          ElevatedButton(
            onPressed: () async {
              if (trackingController.text.isNotEmpty) {
                Navigator.pop(context);
                try {
                  await _orderRepo.updateShipping(widget.orderId, selectedCompany, trackingController.text);
                  _loadOrder();
                  widget.onStatusUpdate?.call(widget.orderId, 'shipped');
                  
                  // Notification handled by Repository

                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Kargo bilgisi kaydedildi ve bildirim gönderildi.'), backgroundColor: Colors.green));
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: Colors.red));
                }
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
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
      default: return status.name;
    }
  }

  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending: return Colors.amber;
      case OrderStatus.confirmed: return Colors.blue;
      case OrderStatus.processing: return Colors.orange;
      case OrderStatus.shipped: return Colors.indigo;
      case OrderStatus.delivered: return Colors.teal;
      case OrderStatus.completed: return Colors.green;
      case OrderStatus.cancelled: return Colors.red;
      default: return Colors.grey;
    }
  }

  String _formatCurrency(double value) {
    return '₺${value.toStringAsFixed(2).replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (m) => '${m[1]}.')}';
  }

  String _formatDate(DateTime? date) {
    if (date == null) return '-';
    return '${date.day.toString().padLeft(2, '0')}.${date.month.toString().padLeft(2, '0')}.${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    // Embedded View - No AdminLayout or Scaffold
    return _isLoading 
        ? const Center(child: CircularProgressIndicator())
        : _order == null
            ? const Center(child: Text('Sipariş bulunamadı'))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    // Custom Header with Nav and Actions
                    _buildHeader(isDesktop),
                    const SizedBox(height: 24),

                    // Header Card (Summary)
                    _buildHeaderCard(isDesktop),
                    const SizedBox(height: 24),

                    // Status Timeline
                    _buildStatusTimeline(),
                    const SizedBox(height: 24),
                    
                    if (isDesktop)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left Column - Main Content (Products only)
                          Expanded(
                            flex: 3,
                            child: _buildProductsSection(),
                          ),
                          const SizedBox(width: 24),
                          // Right Column - Combined Info Panel
                          Expanded(
                            flex: 2,
                            child: _buildCombinedInfoPanel(),
                          ),
                        ],
                      )
                    else 
                       Column(
                          children: [
                            _buildCustomerSection(),
                            const SizedBox(height: 16),
                            _buildProductsSection(),
                            const SizedBox(height: 16),
                            _buildShippingSection(),
                            const SizedBox(height: 16),
                            _buildNotesSection(),
                          ],
                       ),
                    ],
                  ),
          );
  }

  Widget _buildStatusTimeline() {
    if (_order!.statusEnum == OrderStatus.cancelled) {
       return Card(
         color: Colors.red.shade50,
         elevation: 0,
         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.red.shade200)),
         child: Padding(
           padding: const EdgeInsets.all(16),
           child: Row(
             children: [
               const Icon(LucideIcons.xCircle, color: Colors.red),
               const SizedBox(width: 12),
               Text(
                 'Bu sipariş ${_getStatusLabel(_order!.statusEnum).toLowerCase()} durumundadır.', 
                 style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)
               ),
             ],
           ),
         ),
       );
    }

    final steps = [
      {'id': OrderStatus.pending, 'label': 'Beklemede', 'icon': LucideIcons.clock},
      {'id': OrderStatus.confirmed, 'label': 'Onaylandı', 'icon': LucideIcons.checkCircle},
      {'id': OrderStatus.processing, 'label': 'Hazırlanıyor', 'icon': LucideIcons.package},
      {'id': OrderStatus.shipped, 'label': 'Kargoda', 'icon': LucideIcons.truck},
      {'id': OrderStatus.delivered, 'label': 'Teslim Edildi', 'icon': LucideIcons.home},
      {'id': OrderStatus.completed, 'label': 'Tamamlandı', 'icon': LucideIcons.checkCheck},
    ];

    int currentIndex = steps.indexWhere((s) => s['id'] == _order!.status);
    if (currentIndex == -1) currentIndex = 0; // Default or unknown

    return Card(
      elevation: 0,
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Theme.of(context).dividerColor)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 12),
        child: LayoutBuilder(
          builder: (context, constraints) {
             // Simple responsive implementation
             final isSmall = constraints.maxWidth < 600;
             return Row(
               children: steps.asMap().entries.map((entry) {
                 final index = entry.key;
                 final step = entry.value;
                 final isCompleted = index <= currentIndex;
                 final isCurrent = index == currentIndex;
                 final isLast = index == steps.length - 1;
                 
                 final color = isCompleted ? AppColors.primary : AppColors.lightBorder;
                 final textColor = isCurrent ? AppColors.primary : (isCompleted ? Colors.black87 : Colors.grey.shade400);

                 return Expanded(
                   child: Column(
                     children: [
                       // Icon & Line
                       Row(
                         children: [
                           Expanded(child: Container(height: 2, color: index == 0 ? Colors.transparent : (isCompleted ? AppColors.primary : AppColors.lightBorder))),
                           Container(
                             width: 32, height: 32,
                             decoration: BoxDecoration(
                               color: isCompleted ? AppColors.primary : Colors.transparent,
                               border: Border.all(color: color, width: 2),
                               shape: BoxShape.circle,
                             ),
                             child: Icon(step['icon'] as IconData, size: 14, color: isCompleted ? Colors.white : AppColors.lightBorder),
                           ),
                           Expanded(child: Container(height: 2, color: isLast ? Colors.transparent : (index < currentIndex ? AppColors.primary : AppColors.lightBorder))),
                         ],
                       ),
                       const SizedBox(height: 8),
                       if (!isSmall || isCurrent)
                       Text(
                         step['label'] as String, 
                         textAlign: TextAlign.center,
                         style: TextStyle(fontSize: 11, fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal, color: textColor)
                       ),
                     ],
                   ),
                 );
               }).toList(),
             );
          }
        ),
      ),
    );
  }

  Widget _buildHeaderCard(bool isDesktop) {
    return Card(
      elevation: 0,
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Theme.of(context).dividerColor)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: isDesktop 
          ? Row(
            children: [
               Column(
                 crossAxisAlignment: CrossAxisAlignment.start,
                 children: [
                   Text('Sipariş #${_order!.orderNumber}', style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                   const SizedBox(height: 4),
                   Text('Oluşturulma: ${_formatDate(_order!.createdAt)}', style: TextStyle(color: Colors.grey.shade500)),
                 ],
               ),
               const Spacer(),
               Container(
                 padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                 decoration: BoxDecoration(
                   color: _getStatusColor(_order!.statusEnum).withOpacity(0.1),
                   borderRadius: BorderRadius.circular(20),
                   border: Border.all(color: _getStatusColor(_order!.statusEnum).withOpacity(0.2)),
                 ),
                 child: Row(
                   children: [
                     Icon(LucideIcons.activity, size: 16, color: _getStatusColor(_order!.statusEnum)),
                     const SizedBox(width: 8),
                     Text(_getStatusLabel(_order!.statusEnum), style: TextStyle(color: _getStatusColor(_order!.statusEnum), fontWeight: FontWeight.bold)),
                   ],
                 ),
               ),
               const SizedBox(width: 24),
               Column(
                 crossAxisAlignment: CrossAxisAlignment.end,
                 children: [
                   const Text('Toplam Tutar', style: TextStyle(color: Colors.grey)),
                   Text(_formatCurrency(_order!.total), style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                 ],
               ),
            ],
          )
          : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                    Text('Sipariş #${_order!.orderNumber}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    Container(
                     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                     decoration: BoxDecoration(
                       color: _getStatusColor(_order!.statusEnum).withOpacity(0.1),
                       borderRadius: BorderRadius.circular(20),
                       border: Border.all(color: _getStatusColor(_order!.statusEnum).withOpacity(0.2)),
                     ),
                     child: Text(
                       _getStatusLabel(_order!.statusEnum), 
                       style: TextStyle(color: _getStatusColor(_order!.statusEnum), fontWeight: FontWeight.bold, fontSize: 12)
                    ),
                   ),
                ],
              ),
               const SizedBox(height: 8),
               Text('Oluşturulma: ${_formatDate(_order!.createdAt)}', style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
               const Divider(height: 32),
               Row(
                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
                 children: [
                   const Text('Toplam Tutar', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w600)),
                   Text(_formatCurrency(_order!.total), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                 ],
               ),
            ],
          ),
      ),
    );
  }

  Future<void> _launchWhatsApp(String phone) async {
    // Clean phone number: Remove non-digits
    final cleanPhone = phone.replaceAll(RegExp(r'\D'), '');
    final url = Uri.parse('https://wa.me/$cleanPhone');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('WhatsApp açılamadı')));
    }
  }

  Widget _buildProductsSection() {
    return Card(
      elevation: 0,
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Theme.of(context).dividerColor)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Sipariş İçeriği', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 600),
                child: Table(
                  columnWidths: const {0: FlexColumnWidth(4), 1: FlexColumnWidth(1), 2: FlexColumnWidth(2), 3: FlexColumnWidth(2)},
                  defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                  children: [
                    TableRow(
                      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor))),
                      children: [
                        _buildTableHeader('ÜRÜN'),
                        _buildTableHeader('ADET', align: TextAlign.center),
                        _buildTableHeader('BİRİM', align: TextAlign.right),
                        _buildTableHeader('TOPLAM', align: TextAlign.right),
                      ],
                    ),
                    if (_order!.items != null)
                      ..._order!.items!.map((item) => TableRow(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(item.productName, style: const TextStyle(fontWeight: FontWeight.w500)),
                                if (item.variantName != null) Text(item.variantName!, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                              ],
                            ),
                          ),
                          Text('${item.quantity}', textAlign: TextAlign.center),
                          Text(_formatCurrency(item.unitPrice), textAlign: TextAlign.right),
                          Text(_formatCurrency(item.totalPrice), textAlign: TextAlign.right, style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            _buildSummaryRow('Ara Toplam', _order!.subtotal),
            _buildSummaryRow('Kargo', _order!.shippingCost),
            if (_order!.doorFee > 0) _buildSummaryRow('Kapıda Ödeme', _order!.doorFee),
            if (_order!.discountAmount > 0) _buildSummaryRow('İndirim', -_order!.discountAmount, color: Colors.green),
            const SizedBox(height: 12),
            _buildSummaryRow('Genel Toplam', _order!.total, isBold: true, fontSize: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildTableHeader(String text, {TextAlign align = TextAlign.left}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(text, textAlign: align, style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildSummaryRow(String label, double value, {bool isBold = false, Color? color, double fontSize = 14}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, fontSize: fontSize)),
          Text(
            _formatCurrency(value), 
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal, 
              color: color, 
              fontSize: fontSize,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }

  /// Combined Info Panel - Müşteri, Teslimat, Notlar tek kartta
  Widget _buildCombinedInfoPanel() {
    final theme = Theme.of(context);
    
    // Parse Address JSON
    Map<String, dynamic> addressMap = {};
    try {
      addressMap = _order!.shippingAddress;
    } catch (_) {}

    return Card(
      elevation: 0,
      color: theme.cardTheme.color,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12), 
        side: BorderSide(color: theme.dividerColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // === MÜŞTERİ BİLGİLERİ ===
            Row(
              children: [
                Icon(LucideIcons.user, size: 16, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text('Müşteri', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 12),
            ListTile(
              contentPadding: EdgeInsets.zero,
              dense: true,
              leading: CircleAvatar(
                radius: 18,
                backgroundColor: theme.primaryColor.withOpacity(0.1),
                child: Text(_order!.customerName.isNotEmpty ? _order!.customerName[0].toUpperCase() : '?', style: TextStyle(color: theme.primaryColor, fontWeight: FontWeight.bold)),
              ),
              title: Text(_order!.customerName, style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text(_order!.customerEmail, style: theme.textTheme.bodySmall),
            ),
            if (_order!.customerPhone.isNotEmpty) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(LucideIcons.phone, size: 14, color: Colors.grey),
                  const SizedBox(width: 8),
                  Text(_order!.customerPhone, style: theme.textTheme.bodySmall),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => _launchWhatsApp(_order!.customerPhone),
                    icon: Icon(LucideIcons.messageCircle, size: 14, color: AppColors.whatsapp),
                    label: Text('WhatsApp', style: TextStyle(fontSize: 12, color: AppColors.whatsapp)),
                    style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  ),
                ],
              ),
            ],
            
            const Divider(height: 32),
            
            // === TESLİMAT ADRESİ ===
            Row(
              children: [
                Icon(LucideIcons.mapPin, size: 16, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text('Teslimat Adresi', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                  icon: const Icon(LucideIcons.copy, size: 14, color: Colors.grey),
                  tooltip: 'Adresi Kopyala',
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  onPressed: () {
                    final text = "${_order!.customerName}\n${addressMap['address_line'] ?? addressMap['address'] ?? ''}\n${addressMap['district']} / ${addressMap['city']}\nTel: ${_order!.customerPhone}";
                    Clipboard.setData(ClipboardData(text: text));
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Adres kopyalandı')));
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(_order!.customerName, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text('${addressMap['address_line'] ?? addressMap['address'] ?? ''}', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            Text('${addressMap['district']} / ${addressMap['city']}', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            
            const Divider(height: 32),
            
            // === KARGO BİLGİSİ ===
            Row(
              children: [
                Icon(LucideIcons.truck, size: 16, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text('Kargo', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                const Spacer(),
                TextButton.icon(
                  onPressed: _showShippingDialog,
                  icon: const Icon(LucideIcons.pencil, size: 12),
                  label: const Text('Düzenle', style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(padding: EdgeInsets.zero, minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_order!.shippingCompany != null) ...[
              _buildInfoRow(LucideIcons.building2, 'Firma', _order!.shippingCompany!),
              _buildInfoRow(LucideIcons.hash, 'Takip No', _order!.trackingNumber ?? '-'),
            ] else
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    Icon(LucideIcons.alertCircle, color: Colors.orange, size: 16),
                    const SizedBox(width: 8),
                    const Text('Kargo bilgisi girilmemiş', style: TextStyle(color: Colors.orange, fontSize: 12)),
                  ],
                ),
              ),
            
            const Divider(height: 32),
            
            // === NOTLAR ===
            Row(
              children: [
                Icon(LucideIcons.stickyNote, size: 16, color: theme.primaryColor),
                const SizedBox(width: 8),
                Text('Notlar', style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold)),
                const Spacer(),
                IconButton(
                  icon: const Icon(LucideIcons.edit2, size: 14),
                  onPressed: () {}, // _editNotes not implemented in ShopOrder yet or removed
                  tooltip: 'Düzenle', // Keeping placeholder
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.yellow.shade50, borderRadius: BorderRadius.circular(8)),
              child: Text(
                _order!.notes ?? 'Not yok.',
                style: TextStyle(color: Colors.orange.shade800, fontSize: 13, fontStyle: _order!.notes == null ? FontStyle.italic : FontStyle.normal),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShippingSection() {
    // Parse Address JSON
    Map<String, dynamic> addressMap = {};
    try {
      addressMap = _order!.shippingAddress;
    } catch (_) {}

    return Card(
      elevation: 0,
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Theme.of(context).dividerColor)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Teslimat & Kargo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                if (_order!.statusEnum != OrderStatus.cancelled)
                  TextButton.icon(
                    onPressed: _showShippingDialog,
                    icon: const Icon(LucideIcons.pencil, size: 14),
                    label: const Text('Düzenle'),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (_order!.shippingCompany != null) ...[
              _buildInfoRow(LucideIcons.truck, 'Kargo Firması', _order!.shippingCompany!),
              _buildInfoRow(LucideIcons.hash, 'Takip No', _order!.trackingNumber ?? '-'),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: () {}, // TODO: Open Tracking URL
                icon: const Icon(LucideIcons.externalLink, size: 16),
                label: const Text('Kargo Takip'),
              ),
            ] else ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.orange.shade50, borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    const Icon(LucideIcons.alertCircle, color: Colors.orange),
                    const SizedBox(width: 12),
                    const Expanded(child: Text('Kargo bilgisi henüz girilmemiş.', style: TextStyle(color: Colors.orange))),
                    ElevatedButton(
                      onPressed: _showShippingDialog,
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
                      child: const Text('Kargo Gir'),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                 const Text('Teslimat Adresi', style: TextStyle(fontWeight: FontWeight.bold)),
                 IconButton(
                   icon: const Icon(LucideIcons.copy, size: 14, color: Colors.grey),
                   tooltip: 'Adresi Kopyala',
                   onPressed: () {
                     final text = """
${_order!.customerName}
${addressMap['address_line'] ?? addressMap['address'] ?? ''}
${addressMap['district']} / ${addressMap['city']}
Tel: ${_order!.customerPhone}
""";
                     Clipboard.setData(ClipboardData(text: text));
                     ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Adres kopyalandı')));
                   },
                 ),
              ],
            ),
            const SizedBox(height: 8),
            Text(_order!.customerName, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text('${addressMap['address_line'] ?? addressMap['address'] ?? ''}', style: TextStyle(color: Colors.grey.shade600)),
            Text('${addressMap['district']} / ${addressMap['city']}', style: TextStyle(color: Colors.grey.shade600)),
            if (addressMap['postal_code'] != null) Text(addressMap['postal_code']!, style: TextStyle(color: Colors.grey.shade600)),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomerSection() {
    return Card(
      elevation: 0,
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Theme.of(context).dividerColor)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Müşteri', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(child: Text(_order!.customerName[0].toUpperCase())),
              title: Text(_order!.customerName),
              subtitle: Text(_customer != null ? 'Kayıtlı Müşteri' : 'Misafir', style: TextStyle(fontSize: 12, color: Colors.grey.shade500)),
            ),
            
            if (_customer != null) ...[
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                   Column(
                     children: [
                       Text('${_customer!.totalOrders}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                       Text('Sipariş', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                     ],
                   ),
                   Container(width: 1, height: 24, color: Theme.of(context).dividerColor),
                   Column(
                     children: [
                       Text(_formatCurrency(_customer!.totalSpent), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                       Text('Toplam Harcama', style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                     ],
                   ),
                ],
              ),
            ],

            const Divider(height: 32),
            _buildInfoRow(LucideIcons.mail, 'Email', _order!.customerEmail),
            if (_order!.customerPhone.isNotEmpty) 
               Row(
                 children: [
                   Expanded(child: _buildInfoRow(LucideIcons.phone, 'Telefon', _order!.customerPhone)),
                   const SizedBox(width: 8),
                   ElevatedButton.icon(
                     onPressed: () => _launchWhatsApp(_order!.customerPhone),
                     icon: const Icon(LucideIcons.messageCircle, size: 14),
                     label: const Text('WhatsApp', style: TextStyle(fontSize: 12)),
                     style: ElevatedButton.styleFrom(
                       backgroundColor: AppColors.whatsapp,
                       foregroundColor: Colors.white,
                       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                       minimumSize: Size.zero,
                       tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                     ),
                   ),
                 ],
               ),
            
            // Last Orders
            if (_customerHistory.isNotEmpty) ...[
              const Divider(height: 32),
              const Text('Son Siparişler', style: TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              ..._customerHistory.map((o) => InkWell(
                onTap: () {
                   // Navigate to other order
                   Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => OrderDetailScreen(orderId: o.id!, onBack: widget.onBack)));
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                       Container(
                         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                         decoration: BoxDecoration(
                           color: _getStatusColor(o.statusEnum).withOpacity(0.1),
                           borderRadius: BorderRadius.circular(4),
                         ),
                         child: Text('#${o.orderNumber}', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: _getStatusColor(o.statusEnum))),
                       ),
                       const SizedBox(width: 12),
                       Text(_formatDate(o.createdAt).split(' ')[0], style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                       const Spacer(),
                       Text(_formatCurrency(o.total), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                ),
              )),
              if (_customerHistory.length >= 5)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: TextButton(
                    onPressed: () {}, // TODO: Navigate to Customer Detail
                    child: const Text('Tümünü Gör', style: TextStyle(fontSize: 12)),
                    style: TextButton.styleFrom(minimumSize: Size.zero, padding: EdgeInsets.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _printInvoice() async {
    if (_order == null) return;
    try {
      final invoiceService = InvoiceService();
      await invoiceService.printInvoice(_order!);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Fatura oluşturulurken hata: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Future<void> _editNotes() async {
    final controller = TextEditingController(text: _order!.notes);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yönetici Notu'),
        content: TextField(
          controller: controller,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'Sipariş ile ilgili notlar...',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('İptal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );

    if (result != null) {
      await _orderRepo.updateNotes(widget.orderId, result);
      _loadOrder();
    }
  }

  Widget _buildNotesSection() {
    return Card(
      elevation: 0,
      color: Theme.of(context).cardTheme.color,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Theme.of(context).dividerColor)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Notlar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                IconButton(
                  icon: const Icon(LucideIcons.edit2, size: 16), 
                  onPressed: _editNotes,
                  tooltip: 'Notu Düzenle',
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.yellow.shade50, borderRadius: BorderRadius.circular(8)),
              child: Text(
                _order!.notes ?? 'Not yok.',
                style: TextStyle(color: Colors.orange.shade800, fontStyle: _order!.notes == null ? FontStyle.italic : FontStyle.normal),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActions(bool isDesktop) {
     return [
        OutlinedButton.icon(
          onPressed: _printInvoice,
          icon: const Icon(LucideIcons.printer, size: 16),
          label: const Text('Fatura Yazdır'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            backgroundColor: Theme.of(context).cardColor,
          ),
        ),
        const SizedBox(width: 12),
        PopupMenuButton<String>(
          offset: const Offset(0, 48),
          color: Theme.of(context).cardColor, // Clean white/card background
          surfaceTintColor: Colors.transparent, // Remove M3 tint
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Text('Durum Güncelle', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                SizedBox(width: 8),
                Icon(LucideIcons.chevronDown, color: Colors.white, size: 16),
              ],
            ),
          ),
          onSelected: _updateStatus,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 4,
          shadowColor: Colors.black26,
          itemBuilder: (context) => [
            PopupMenuItem(value: 'processing', child: Row(children: [Icon(LucideIcons.package, size: 16, color: Colors.blueGrey), const SizedBox(width: 12), const Text('Hazırla')])),
            PopupMenuItem(value: 'shipped', child: Row(children: [Icon(LucideIcons.truck, size: 16, color: Colors.blueGrey), const SizedBox(width: 12), const Text('Kargola')])),
            PopupMenuItem(value: 'delivered', child: Row(children: [Icon(LucideIcons.checkCircle, size: 16, color: Colors.blueGrey), const SizedBox(width: 12), const Text('Teslim Edildi')])),
            PopupMenuItem(value: 'completed', child: Row(children: [Icon(LucideIcons.checkCheck, size: 16, color: Colors.blueGrey), const SizedBox(width: 12), const Text('Tamamla')])),
            const PopupMenuDivider(),
            PopupMenuItem(value: 'cancelled', child: Row(children: [Icon(LucideIcons.xCircle, size: 16, color: Colors.red.shade300), const SizedBox(width: 12), Text('İptal Et', style: TextStyle(color: Colors.red.shade400))])),
          ],
        ),
     ];
  }

  Widget _buildHeader(bool isDesktop) {
    if (isDesktop) {
      return Row(
        children: [
          IconButton(
            onPressed: widget.onBack,
            icon: const Icon(LucideIcons.arrowLeft, size: 20),
            style: IconButton.styleFrom(
              backgroundColor: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Theme.of(context).dividerColor)),
            ),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SİPARİŞ YÖNETİMİ',
                style: TextStyle(
                  fontSize: 11, 
                  fontWeight: FontWeight.bold, 
                  color: Theme.of(context).primaryColor, 
                  letterSpacing: 1.0
                )
              ),
              const SizedBox(height: 4),
              const Text(
                'Sipariş Detayı', 
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5)
              ),
            ],
          ),
          const Spacer(),
          if (_order != null) ..._buildActions(isDesktop),
        ],
      );
    } else {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: widget.onBack,
                icon: const Icon(LucideIcons.arrowLeft, size: 20),
                style: IconButton.styleFrom(
                  backgroundColor: Theme.of(context).cardColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Theme.of(context).dividerColor)),
                ),
              ),
              if (_order != null)
                PopupMenuButton<String>(
                  color: Theme.of(context).cardColor,
                  surfaceTintColor: Colors.transparent,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      children: [
                        Text('İşlemler', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        SizedBox(width: 4),
                        Icon(LucideIcons.chevronDown, color: Colors.white, size: 16),
                      ],
                    ),
                  ),
                  onSelected: (val) {
                    if (val == 'print') _printInvoice();
                    else _updateStatus(val);
                  },
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  elevation: 4,
                  shadowColor: Colors.black26,
                  itemBuilder: (context) => [
                    PopupMenuItem(value: 'print', child: Row(children: [Icon(LucideIcons.printer, size: 16, color: Colors.blueGrey), const SizedBox(width: 12), const Text('Fatura Yazdır')])),
                    const PopupMenuDivider(),
                    PopupMenuItem(value: 'processing', child: Row(children: [Icon(LucideIcons.package, size: 16, color: Colors.blueGrey), const SizedBox(width: 12), const Text('Hazırla')])),
                    PopupMenuItem(value: 'shipped', child: Row(children: [Icon(LucideIcons.truck, size: 16, color: Colors.blueGrey), const SizedBox(width: 12), const Text('Kargola')])),
                    PopupMenuItem(value: 'delivered', child: Row(children: [Icon(LucideIcons.checkCircle, size: 16, color: Colors.blueGrey), const SizedBox(width: 12), const Text('Teslim Edildi')])),
                    PopupMenuItem(value: 'completed', child: Row(children: [Icon(LucideIcons.checkCheck, size: 16, color: Colors.blueGrey), const SizedBox(width: 12), const Text('Tamamla')])),
                    const PopupMenuDivider(),
                    PopupMenuItem(value: 'cancelled', child: Row(children: [Icon(LucideIcons.xCircle, size: 16, color: Colors.red), const SizedBox(width: 12), Text('İptal Et', style: TextStyle(color: Colors.red.shade400))])),
                    PopupMenuItem(value: 'refunded', child: Row(children: [Icon(LucideIcons.undo2, size: 16, color: Colors.orange), const SizedBox(width: 12), Text('İade Et', style: TextStyle(color: Colors.orange.shade400))])),
                  ],
                ),
            ],
          ),
          const SizedBox(height: 16),
          const Text(
            'Sipariş Detayı', 
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: -0.5)
          ),
        ],
      );
    }
  }
}
