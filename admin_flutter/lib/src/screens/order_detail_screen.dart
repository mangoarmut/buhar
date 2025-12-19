import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';

class OrderDetailScreen extends StatefulWidget {
  final String orderId;
  final Function(String orderId, String newStatus)? onStatusUpdate;

  const OrderDetailScreen({
    super.key,
    required this.orderId,
    this.onStatusUpdate,
  });

  @override
  State<OrderDetailScreen> createState() => _OrderDetailScreenState();
}

class _OrderDetailScreenState extends State<OrderDetailScreen> {
  final _orderRepo = OrderRepository();
  Order? _order;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadOrder();
  }

  Future<void> _loadOrder() async {
    setState(() => _isLoading = true);
    final order = await _orderRepo.getById(widget.orderId);
    setState(() {
      _order = order;
      _isLoading = false;
    });
  }

  Future<void> _updateStatus(String newStatus) async {
    await _orderRepo.updateStatus(widget.orderId, newStatus);
    widget.onStatusUpdate?.call(widget.orderId, newStatus);
    _loadOrder();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Durum güncellendi: ${_getStatusLabel(newStatus)}')),
      );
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
    return '₺${value.toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_order != null ? '#${_order!.orderNumber}' : 'Sipariş Detay'),
        actions: [
          if (_order != null && _order!.isActive)
            PopupMenuButton<String>(
              icon: const Icon(LucideIcons.moreVertical),
              onSelected: _updateStatus,
              itemBuilder: (context) => [
                if (_order!.status == 'pending')
                  const PopupMenuItem(value: 'confirmed', child: Text('✓ Onayla')),
                if (_order!.status == 'confirmed')
                  const PopupMenuItem(value: 'processing', child: Text('📦 Hazırla')),
                if (_order!.status == 'processing')
                  const PopupMenuItem(value: 'shipped', child: Text('🚚 Kargoya Ver')),
                if (_order!.status == 'shipped')
                  const PopupMenuItem(value: 'delivered', child: Text('✅ Teslim Edildi')),
                if (_order!.status == 'delivered')
                  const PopupMenuItem(value: 'completed', child: Text('🎉 Tamamla')),
                const PopupMenuDivider(),
                const PopupMenuItem(value: 'cancelled', child: Text('❌ İptal Et')),
              ],
            ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _order == null
              ? const Center(child: Text('Sipariş bulunamadı'))
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Status Card
                      _buildStatusCard(),
                      const SizedBox(height: 24),

                      // Customer Info
                      _buildSection('Müşteri Bilgileri', [
                        _buildInfoRow(LucideIcons.user, 'Ad Soyad', _order!.customerName),
                        _buildInfoRow(LucideIcons.mail, 'E-posta', _order!.customerEmail),
                        _buildInfoRow(LucideIcons.phone, 'Telefon', _order!.customerPhone),
                      ]),
                      const SizedBox(height: 24),

                      // Shipping Address
                      _buildSection('Teslimat Adresi', [
                        _buildAddressCard(),
                      ]),
                      const SizedBox(height: 24),

                      // Order Items
                      _buildSection('Ürünler', [
                        if (_order!.items != null)
                          ..._order!.items!.map((item) => _buildOrderItemCard(item)),
                      ]),
                      const SizedBox(height: 24),

                      // Payment Summary
                      _buildSection('Ödeme Özeti', [
                        _buildPriceRow('Ara Toplam', _order!.subtotal),
                        if (_order!.shippingCost > 0)
                          _buildPriceRow('Kargo', _order!.shippingCost),
                        if (_order!.doorFee > 0)
                          _buildPriceRow('Kapıda Ödeme', _order!.doorFee),
                        if (_order!.discountAmount > 0)
                          _buildPriceRow('İndirim', -_order!.discountAmount, isDiscount: true),
                        const Divider(),
                        _buildPriceRow('Toplam', _order!.total, isBold: true),
                      ]),
                    ],
                  ),
                ),
    );
  }

  Widget _buildStatusCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: _getStatusColor(_order!.status).withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                _getStatusIcon(_order!.status),
                color: _getStatusColor(_order!.status),
                size: 32,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _getStatusLabel(_order!.status),
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: _getStatusColor(_order!.status),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Ödeme: ${_order!.paymentMethod == 'transfer' ? 'Havale/EFT' : 'Kapıda Ödeme'}',
                    style: TextStyle(color: Colors.grey.shade500),
                  ),
                ],
              ),
            ),
            Text(
              _formatCurrency(_order!.total),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status) {
      case 'pending': return LucideIcons.clock;
      case 'confirmed': return LucideIcons.checkCircle;
      case 'processing': return LucideIcons.package;
      case 'shipped': return LucideIcons.truck;
      case 'delivered': return LucideIcons.home;
      case 'completed': return LucideIcons.checkCircle2;
      case 'cancelled': return LucideIcons.xCircle;
      default: return LucideIcons.helpCircle;
    }
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: children),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: Colors.grey),
          const SizedBox(width: 12),
          Text('$label:', style: TextStyle(color: Colors.grey.shade500)),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
        ],
      ),
    );
  }

  Widget _buildAddressCard() {
    final addr = _order!.shippingAddress;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (addr['address_line'] != null)
          Text(addr['address_line'], style: const TextStyle(fontWeight: FontWeight.w500)),
        if (addr['district'] != null || addr['city'] != null)
          Text('${addr['district'] ?? ''} / ${addr['city'] ?? ''}'),
        if (addr['postal_code'] != null)
          Text('Posta Kodu: ${addr['postal_code']}'),
      ],
    );
  }

  Widget _buildOrderItemCard(OrderItem item) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(LucideIcons.package, color: Colors.grey),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.productName, style: const TextStyle(fontWeight: FontWeight.w500)),
                if (item.variantName != null)
                  Text(item.variantName!, style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
              ],
            ),
          ),
          Text('${item.quantity}x', style: TextStyle(color: Colors.grey.shade500)),
          const SizedBox(width: 12),
          Text(_formatCurrency(item.totalPrice), style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildPriceRow(String label, double amount, {bool isBold = false, bool isDiscount = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal)),
          Text(
            isDiscount ? '-${_formatCurrency(amount.abs())}' : _formatCurrency(amount),
            style: TextStyle(
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: isDiscount ? Colors.green : null,
              fontSize: isBold ? 18 : 14,
            ),
          ),
        ],
      ),
    );
  }
}
