import 'dart:async';
import '../theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';
import '../theme/theme_provider.dart';
import '../models/models.dart';
import '../repositories/repositories.dart';
import '../widgets/widgets.dart';
import '../widgets/data_grid.dart';

class CustomersScreen extends StatefulWidget {
  const CustomersScreen({super.key});

  @override
  State<CustomersScreen> createState() => _CustomersScreenState();
}

class _CustomersScreenState extends State<CustomersScreen> {
  final _customerRepo = CustomerRepository();
  
  List<Customer> _customers = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  int _currentPage = 1;
  int _pageSize = 10;
  String _searchQuery = '';
  Timer? _debounce;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadCustomers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadCustomers({bool loadMore = false}) async {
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
      final customers = await _customerRepo.getCustomers(
        page: loadMore ? _currentPage + 1 : 1,
        limit: _pageSize,
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        storeId: Provider.of<UserProvider>(context, listen: false).currentStoreId,
      );
      
      setState(() {
        if (loadMore) {
          _customers.addAll(customers);
          _currentPage++;
        } else {
          _customers = customers;
        }
        _hasMore = customers.length >= _pageSize;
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

  String _formatCurrency(double value) {
    return '₺${value.toStringAsFixed(2)}';
  }

  // Bulk Selection State
  final Set<String> _selectedIds = {};

  void _toggleSelection(String id) {
    setState(() {
      if (_selectedIds.contains(id)) {
        _selectedIds.remove(id);
      } else {
        _selectedIds.add(id);
      }
    });
  }

  void _selectAll() {
    setState(() {
      if (_selectedIds.length == _customers.length) {
        _selectedIds.clear();
      } else {
        _selectedIds.addAll(_customers.map((c) => c.id));
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Responsive Layout breakpoints
    final isDesktop = MediaQuery.of(context).size.width >= 1000;
    final isMobile = MediaQuery.of(context).size.width < 600;
    final padding = isMobile ? 12.0 : 24.0;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // 1. Header & Stats
          Padding(
            padding: EdgeInsets.all(padding),
            child: Column(
              children: [
                // Header Row
                isMobile 
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('MÜŞTERİ YÖNETİMİ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary)),
                        const Text('Müşteriler', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                         const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: () {
                                // TODO: Export or Add Customer
                              },
                              icon: const Icon(LucideIcons.download, size: 16),
                              label: const Text('Dışa Aktar', style: TextStyle(fontSize: 12)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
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
                            Text('MÜŞTERİ YÖNETİMİ', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: AppColors.primary, letterSpacing: 0.5)),
                            const Text('Müşteriler', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        Row(
                          children: [
                             IconButton(
                              icon: const Icon(LucideIcons.refreshCw),
                              onPressed: () => _loadCustomers(),
                              tooltip: 'Yenile',
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton.icon(
                              onPressed: () {
                                // TODO: Export customers
                              },
                              icon: const Icon(LucideIcons.download, size: 18),
                              label: const Text('Dışa Aktar'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
              ],
            ),
          ),


          // 2. Bulk Action Bar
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
                     onPressed: (){}, // TODO: Bulk Mail
                     icon: const Icon(LucideIcons.mail, size: 18, color: AppColors.primary),
                     tooltip: 'E-posta Gönder',
                   ),
                   IconButton(
                     onPressed: () => setState(() => _selectedIds.clear()), 
                     icon: const Icon(LucideIcons.x, size: 18, color: AppColors.primary),
                     tooltip: 'Seçimi Temizle',
                   ),
                ],
              ),
            ),
          
          if (_selectedIds.isNotEmpty) const SizedBox(height: 16),

          // 3. Filters
          if (_selectedIds.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(horizontal: padding),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Müşteri ara (isim, e-posta)...',
                      prefixIcon: const Icon(LucideIcons.search, size: 20, color: AppColors.slate400),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.slate200)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: const BorderSide(color: AppColors.slate200)),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 0),
                    ),
                    onChanged: (value) {
                      if (_debounce?.isActive ?? false) _debounce!.cancel();
                      _debounce = Timer(const Duration(milliseconds: 500), () {
                        setState(() {
                          _searchQuery = value;
                          _currentPage = 1;
                        });
                        _loadCustomers();
                      });
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Container(
                  width: 100,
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
                        DropdownMenuItem(value: 10, child: Text(' 10 / sf')),
                        DropdownMenuItem(value: 20, child: Text(' 20 / sf')),
                        DropdownMenuItem(value: 50, child: Text(' 50 / sf')),
                        DropdownMenuItem(value: 100, child: Text(' 100 / sf')),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _pageSize = value;
                            _currentPage = 1;
                          });
                          _loadCustomers();
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // 4. Customer List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _customers.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(LucideIcons.users, size: 64, color: AppColors.slate300),
                            const SizedBox(height: 16),
                            const Text('Müşteri bulunamadı', style: TextStyle(color: AppColors.slate500)),
                          ],
                        ),
                      )
                    : _buildCustomerList(),
          ),
          
           if (_hasMore)
             Padding(
               padding: const EdgeInsets.all(16),
               child: Center(
                 child: OutlinedButton(
                   onPressed: () => _loadCustomers(loadMore: true),
                   child: _isLoadingMore ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Text('Daha Fazla Yükle'),
                 ),
               ),
             ),
        ],
      ),
    );
  }

  Widget _buildCustomerList() {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      itemCount: _customers.length,
      itemBuilder: (context, index) {
        final customer = _customers[index];
        final isSelected = _selectedIds.contains(customer.id);
        
        return AdminListTile(
          isSelected: isSelected,
          onSelect: (val) => _toggleSelection(customer.id),
          onTap: () => _showCustomerDetail(customer),
          
          leading: Container(
            width: 48, height: 48,
            decoration: BoxDecoration(color: Colors.orange.shade50, shape: BoxShape.circle),
            child: customer.avatarUrl != null && customer.avatarUrl!.isNotEmpty
               ? ClipOval(child: NetworkImageWrapper(imageUrl: customer.avatarUrl!, fit: BoxFit.cover, borderRadius: 0))
               : Center(child: Text(customer.initials, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.orange.shade800))),
          ),
          
          title: Text(customer.fullName, overflow: TextOverflow.ellipsis),
          
          subtitle: Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               Text(customer.email, style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
               if (customer.phone != null) Text(customer.phone!, style: const TextStyle(fontSize: 11, color: AppColors.slate400)),
             ],
          ),
          
          statusBadge: Container(
             padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
             decoration: BoxDecoration(color: AppColors.slate100, borderRadius: BorderRadius.circular(4)),
             child: Text('${customer.totalOrders} Sipariş', style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
          ),
          
          trailing: Text(_formatCurrency(customer.totalSpent), style: const TextStyle(fontWeight: FontWeight.bold, color: AppColors.success)),
          
          actions: [
             IconButton(
               icon: const Icon(LucideIcons.eye, size: 20, color: AppColors.slate400),
               onPressed: () => _showCustomerDetail(customer),
             ),
          ],
        );
      },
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

  void _showCustomerDetail(Customer customer) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: Theme.of(context).scaffoldBackgroundColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle
            const SizedBox(height: 12),
            Center(
              child: Container(
                width: 40, 
                height: 4, 
                decoration: BoxDecoration(
                  color: AppColors.lightBorder, 
                  borderRadius: BorderRadius.circular(2)
                )
              ),
            ),
            const SizedBox(height: 12),
            
            // Scrollable Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header Profile
                    Row(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: customer.avatarUrl == null ? LinearGradient(
                              colors: [Colors.orange.shade300, Colors.orange.shade600],
                            ) : null,
                          ),
                          child: customer.avatarUrl != null && customer.avatarUrl!.isNotEmpty 
                              ? ClipOval(child: NetworkImageWrapper(imageUrl: customer.avatarUrl, fit: BoxFit.cover, borderRadius: 0)) 
                              : Center(
                                  child: Text(
                                    customer.initials,
                                    style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
                                  ),
                                ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(customer.fullName, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                              if (customer.company != null)
                                Text(customer.company!, style: TextStyle(color: Colors.grey.shade600)),
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: Colors.green.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Aktif Müşteri', 
                                  style: TextStyle(color: Colors.green, fontSize: 12, fontWeight: FontWeight.bold)
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    
                    // Stats Grid
                    Row(
                      children: [
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.blue.withOpacity(0.1)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Toplam Sipariş', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                const SizedBox(height: 4),
                                Text('${customer.totalOrders}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.blue)),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.green.withOpacity(0.05),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.green.withOpacity(0.1)),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Harcama', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                const SizedBox(height: 4),
                                Text(_formatCurrency(customer.totalSpent), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 32),
                    
                    // Contact Info
                    _buildInfoSection('İletişim Bilgileri', [
                      _buildInfoRow(LucideIcons.mail, 'E-posta', customer.email),
                      if (customer.phone != null) ...[
                        Row(
                          children: [
                            Expanded(child: _buildInfoRow(LucideIcons.phone, 'Telefon', customer.phone!)),
                            const SizedBox(width: 8),
                            SizedBox(
                              height: 32,
                              child: ElevatedButton.icon(
                                onPressed: () => _launchWhatsApp(customer.phone!),
                                icon: const Icon(LucideIcons.messageCircle, size: 14),
                                label: const Text('WhatsApp', style: TextStyle(fontSize: 12)),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.whatsapp,
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ]),
      
                    const SizedBox(height: 24),
      
                    // Shipping Address
                    if (customer.shippingAddress != null) ...[
                      const Divider(),
                      const SizedBox(height: 24),
                      _buildInfoSection('Teslimat Adresi', [
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Theme.of(context).dividerColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Icon(LucideIcons.mapPin, size: 16, color: Colors.orange),
                                  const SizedBox(width: 8),
                                  Text(
                                    customer.shippingAddress!['title'] ?? 'Ev Adresi', 
                                    style: const TextStyle(fontWeight: FontWeight.bold)
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _formatAddress(customer.shippingAddress!),
                                style: TextStyle(color: Colors.grey.shade600, height: 1.5),
                              ),
                            ],
                          ),
                        ),
                      ]),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoSection(String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 12),
        ...children,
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

  Widget _buildStatRow(String label, String value, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(value, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  String _formatAddress(Map<String, dynamic> addr) {
    final parts = <String>[];
    if (addr['address_line'] != null) parts.add(addr['address_line']);
    if (addr['district'] != null) parts.add(addr['district']);
    if (addr['city'] != null) parts.add(addr['city']);
    if (addr['postal_code'] != null) parts.add('Posta Kodu: ${addr['postal_code']}');
    return parts.join('\n');
  }
}
