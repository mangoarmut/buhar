import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../repositories/product_repository.dart';
import '../theme/theme_provider.dart';

class StockRequestsScreen extends StatefulWidget {
  const StockRequestsScreen({super.key});

  @override
  State<StockRequestsScreen> createState() => _StockRequestsScreenState();
}

class _StockRequestsScreenState extends State<StockRequestsScreen> {
  final _repo = ProductRepository();
  List<dynamic> _requests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRequests();
  }

  Future<void> _loadRequests() async {
    setState(() => _isLoading = true);
    try {
      final data = await _repo.getStockRequests();
      setState(() {
        _requests = data;
        _isLoading = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
      }
    }
  }

  Future<void> _handleAction(int requestId, bool approve) async { // Changed to int
    try {
      if (approve) {
        await _repo.applyApprovedStock(requestId); // OK
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Talep onaylandı ve stok güncellendi ✅'), backgroundColor: Colors.green));
      } else {
        await _repo.updateStockRequestStatus(requestId, 'rejected'); // OK
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Talep reddedildi ❌'), backgroundColor: Colors.red));
      }
      _loadRequests();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('İşlem hatası: $e'), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('ONAY BEKLEYENLER', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 1.0)),
                    const SizedBox(height: 4),
                    const Text('Stok Değişiklik Talepleri', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
                IconButton(
                  onPressed: _loadRequests,
                  icon: const Icon(LucideIcons.refreshCw),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: _isLoading 
              ? const Center(child: CircularProgressIndicator())
              : _requests.isEmpty 
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(LucideIcons.checkCircle, size: 64, color: Colors.green.withOpacity(0.5)),
                          const SizedBox(height: 16),
                          Text('Bekleyen talep yok 🎉', style: TextStyle(color: Colors.grey.shade500)),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: _requests.length,
                      itemBuilder: (context, index) {
                        final req = _requests[index];
                        final product = req['products'];
                        final warehouse = req['warehouses'];
                        final requester = req['profiles'];
                        final requesterName = requester != null ? '${requester['first_name']} ${requester['last_name']}' : 'Bilinmeyen Kullanıcı';
                        
                        return Card(
                          margin: const EdgeInsets.only(bottom: 12),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            side: BorderSide(color: Theme.of(context).dividerColor),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: LayoutBuilder(
                              builder: (context, constraints) {
                                final isSmall = constraints.maxWidth < 600;
                                
                                return Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.amber.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(LucideIcons.alertTriangle, color: Colors.amber),
                                    ),
                                    const SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            product?['name'] ?? 'Silinmiş Ürün', 
                                            style: const TextStyle(fontWeight: FontWeight.bold),
                                            maxLines: 1, 
                                            overflow: TextOverflow.ellipsis
                                          ),
                                          const SizedBox(height: 4),
                                          Text('Talep Eden: $requesterName', style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                                          Text('Depo: ${warehouse?['name'] ?? 'Genel'}', style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                                          if (req['reason'] != null)
                                            Padding(
                                              padding: const EdgeInsets.only(top: 4),
                                              child: Text(
                                                'Sebep: ${req['reason']}', 
                                                style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 13),
                                                maxLines: 2, 
                                                overflow: TextOverflow.ellipsis
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (!isSmall) ...[
                                      const SizedBox(width: 16),
                                      Column(
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text('Mevcut: ${req['current_quantity'] ?? 0}', style: TextStyle(color: Colors.grey.shade500, fontSize: 12)),
                                          Row(
                                            children: [
                                              const Icon(LucideIcons.arrowRight, size: 14, color: Colors.grey),
                                              const SizedBox(width: 4),
                                              Text(
                                                '${req['requested_quantity'] ?? 0}', 
                                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                    const SizedBox(width: 24),
                                    Row(
                                      children: [
                                        IconButton(
                                          onPressed: () => _handleAction(req['id'], false),
                                          icon: const Icon(LucideIcons.xCircle, color: Colors.red),
                                          tooltip: 'Reddet',
                                        ),
                                        IconButton(
                                          onPressed: () => _handleAction(req['id'], true),
                                          icon: const Icon(LucideIcons.checkCircle, color: Colors.green),
                                          tooltip: 'Onayla',
                                        ),
                                      ],
                                    ),
                                  ],
                                );
                              }
                            ),
                          ),
                        );
                      },
                    ),
          ),
        ],
      ),
    );
  }
}
