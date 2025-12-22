import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart'; // Added
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../services/notification_service.dart';
import '../widgets/admin_layout.dart';
import '../theme/theme_provider.dart';
import 'dashboard_screen.dart';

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
  
  Order? _order;
  Customer? _customer;
  List<ShippingCompany> _shippingCompanies = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrder();
    _loadShippingCompanies();
  }

  Future<void> _loadOrder() async {
    setState(() => _isLoading = true);
    final order = await _orderRepo.getById(widget.orderId);
    
    Customer? customer;
    if (order != null && order.userId != null) {
      try {
        customer = await _customerRepo.getById(order.userId!);
      } catch (_) {
        // Silent fail if customer not found
      }
    }

    if (mounted) {
      setState(() {
        _order = order;
        _customer = customer;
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
    
    print('Checking for Push Notification: Status=$newStatus, UserId=${_order?.userId}');

    // Auto-send notification based on status
    if (_order?.userId != null) {
       String? title;
       String? body;

       switch (newStatus) {
         case 'confirmed':
           title = 'Siparişiniz Onaylandı ✅';
           body = 'Siparişiniz #${_order!.orderNumber} onaylandı. Hazırlanma aşamasına geçilecek.';
           break;
         case 'processing':
           title = 'Siparişiniz Hazırlanıyor ⚙️';
           body = 'Siparişiniz #${_order!.orderNumber} hazırlanmaya başlandı. En kısa sürede kargoya verilecek.';
           break;
         case 'shipped':
           title = 'Siparişiniz Kargolandı! 📦';
           body = 'Siparişiniz #${_order!.orderNumber} kargoya verildi. Takip etmek için tıklayın.';
           break;
         case 'delivered':
           title = 'Siparişiniz Teslim Edildi ✅';
           body = 'Siparişiniz #${_order!.orderNumber} teslim edildi. İyi günlerde kullanın!';
           break;
         case 'completed':
           title = 'Sipariş Tamamlandı 🎉';
           body = 'Siparişiniz #${_order!.orderNumber} başarıyla tamamlandı. Bizi tercih ettiğiniz için teşekkürler!';
           break;
         case 'cancelled':
           title = 'Sipariş İptal Edildi ❌';
           body = 'Siparişiniz #${_order!.orderNumber} iptal edildi.';
           break;
         case 'refunded':
           title = 'İade İşlemi Başlatıldı 💸';
           body = 'Siparişiniz #${_order!.orderNumber} için iade işlemi yapıldı.';
           break;
       }

       if (title != null && body != null) {
         print('Triggering Auto-Notification for $newStatus...');
         try {
           await _notificationService.sendPush(
             userId: _order!.userId!,
             title: title,
             body: body,
           );
           if (mounted) {
             ScaffoldMessenger.of(context).showSnackBar(
               SnackBar(content: Text('Bildirim gönderildi: $title'), backgroundColor: Colors.blue),
             );
           }
         } catch (e) {
            print('Notification error: $e');
         }
       }
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Durum güncellendi: ${_getStatusLabel(newStatus)}'), backgroundColor: Colors.green),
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
                  
                  // Auto-send notification
                  if (_order?.userId != null) {
                     _notificationService.sendPush(
                       userId: _order!.userId!,
                       title: 'Siparişiniz Kargolandı! 📦',
                       body: 'Siparişiniz #${_order!.orderNumber} kargoya verildi. Takip no: ${trackingController.text}',
                     ).catchError((e) => print('Notify Error: $e'));
                  }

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

  String _getStatusLabel(String status) {
    switch (status) {
      case 'pending': return 'Beklemede';
      case 'confirmed': return 'Onaylandı';
      case 'processing': return 'Hazırlanıyor';
      case 'shipped': return 'Kargoda';
      case 'delivered': return 'Teslim Edildi';
      case 'completed': return 'Tamamlandı';
      case 'cancelled': return 'İptal';
      case 'refunded': return 'İade';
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
      case 'refunded': return Colors.blueGrey;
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
                    
                    if (isDesktop)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Left Column (Items & Shipping)
                          Expanded(
                            flex: 2,
                            child: Column(
                              children: [
                                _buildProductsSection(),
                                const SizedBox(height: 24),
                                _buildShippingSection(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 24),
                          // Right Column (Customer & Notes)
                          Expanded(
                            flex: 1,
                            child: Column(
                              children: [
                                _buildCustomerSection(),
                                const SizedBox(height: 24),
                                _buildNotesSection(),
                              ],
                            ),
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
                   color: _getStatusColor(_order!.status).withValues(alpha: 0.1),
                   borderRadius: BorderRadius.circular(20),
                   border: Border.all(color: _getStatusColor(_order!.status).withValues(alpha: 0.2)),
                 ),
                 child: Row(
                   children: [
                     Icon(LucideIcons.activity, size: 16, color: _getStatusColor(_order!.status)),
                     const SizedBox(width: 8),
                     Text(_getStatusLabel(_order!.status), style: TextStyle(color: _getStatusColor(_order!.status), fontWeight: FontWeight.bold)),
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
                       color: _getStatusColor(_order!.status).withValues(alpha: 0.1),
                       borderRadius: BorderRadius.circular(20),
                       border: Border.all(color: _getStatusColor(_order!.status).withValues(alpha: 0.2)),
                     ),
                     child: Text(
                       _getStatusLabel(_order!.status), 
                       style: TextStyle(color: _getStatusColor(_order!.status), fontWeight: FontWeight.bold, fontSize: 12)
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
          Text(_formatCurrency(value), style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal, color: color, fontSize: fontSize)),
        ],
      ),
    );
  }

  Widget _buildShippingSection() {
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
                if (_order!.status != 'cancelled')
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
            const Text('Teslimat Adresi', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(_order!.customerName, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text('${_order!.shippingAddress['address_line'] ?? ''}', style: TextStyle(color: Colors.grey.shade600)),
            Text('${_order!.shippingAddress['district']} / ${_order!.shippingAddress['city']}', style: TextStyle(color: Colors.grey.shade600)),
            if (_order!.shippingAddress['postal_code'] != null) Text(_order!.shippingAddress['postal_code']!, style: TextStyle(color: Colors.grey.shade600)),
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
            const Divider(),
            _buildInfoRow(LucideIcons.mail, 'Email', _order!.customerEmail),
            _buildInfoRow(LucideIcons.mail, 'Email', _order!.customerEmail),
            if (_order!.customerPhone.isNotEmpty) ...[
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
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _printInvoice() async {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: Container(
          width: 500,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Fatura Önizleme', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(LucideIcons.x),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 16),
              // Use SelectableText explicitly, though SelectionArea is global now.
              Container(
                padding: const EdgeInsets.all(16),
                color: Colors.grey.shade50,
                child: SelectableText(
                  '''
Fatura Tarihi: ${_formatDate(_order!.createdAt)}
Sipariş No: BS-${_order!.orderNumber}

Müşteri:
${_order!.customerName}
${_order!.shippingAddress}
${_order!.customerPhone}
${_order!.customerEmail}

Ürünler:
------------------------------------------------
${(_order!.items ?? []).map((i) => "${i.productName} (${i.quantity} x ${_formatCurrency(i.unitPrice)}) ... ${_formatCurrency(i.totalPrice)}").join("\n")}
------------------------------------------------

Ara Toplam: ${_formatCurrency(_order!.subtotal)}
Kargo: ${_formatCurrency(_order!.shippingCost)}
İndirim: -${_formatCurrency(_order!.discountAmount)}
GENEL TOPLAM: ${_formatCurrency(_order!.total)}
                  ''',
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                ),
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: () {
                      final text = '''
Fatura Tarihi: ${_formatDate(_order!.createdAt)}
Sipariş No: BS-${_order!.orderNumber}

Müşteri:
${_order!.customerName}
${_order!.shippingAddress}
${_order!.customerPhone}
${_order!.customerEmail}

Ürünler:
------------------------------------------------
${(_order!.items ?? []).map((i) => "${i.productName} (${i.quantity} x ${_formatCurrency(i.unitPrice)}) ... ${_formatCurrency(i.totalPrice)}").join("\n")}
------------------------------------------------

Ara Toplam: ${_formatCurrency(_order!.subtotal)}
Kargo: ${_formatCurrency(_order!.shippingCost)}
İndirim: -${_formatCurrency(_order!.discountAmount)}
GENEL TOPLAM: ${_formatCurrency(_order!.total)}
''';
                      Clipboard.setData(ClipboardData(text: text));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Fatura metni kopyalandı')),
                      );
                    },
                    icon: const Icon(LucideIcons.copy, size: 16),
                    label: const Text('Metni Kopyala'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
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
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'processing', child: Text('📦 Hazırla')),
            const PopupMenuItem(value: 'shipped', child: Text('🚚 Kargola')),
            const PopupMenuItem(value: 'delivered', child: Text('✅ Teslim edildi')),
            const PopupMenuItem(value: 'completed', child: Text('🎉 Tamamla')),
            const PopupMenuDivider(),
            const PopupMenuItem(value: 'cancelled', child: Text('❌ İptal et')),
            const PopupMenuItem(value: 'refunded', child: Text('💸 İade et')),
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
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'print', child: Text('🖨️ Fatura Yazdır')),
                    const PopupMenuDivider(),
                    const PopupMenuItem(value: 'processing', child: Text('📦 Hazırla')),
                    const PopupMenuItem(value: 'shipped', child: Text('🚚 Kargola')),
                    const PopupMenuItem(value: 'delivered', child: Text('✅ Teslim edildi')),
                    const PopupMenuItem(value: 'completed', child: Text('🎉 Tamamla')),
                    const PopupMenuDivider(),
                    const PopupMenuItem(value: 'cancelled', child: Text('❌ İptal et')),
                    const PopupMenuItem(value: 'refunded', child: Text('💸 İade et')),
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
