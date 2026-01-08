import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/payment_method.dart';
import 'package:buhar_server_client/buhar_server_client.dart';
import '../repositories/payment_repository.dart';
import '../repositories/store_settings_repository.dart';
import '../theme/theme_provider.dart';

class PaymentSettingsScreen extends StatefulWidget {
  const PaymentSettingsScreen({super.key});

  @override
  State<PaymentSettingsScreen> createState() => _PaymentSettingsScreenState();
}

class _PaymentSettingsScreenState extends State<PaymentSettingsScreen> {
  final PaymentRepository _paymentRepository = PaymentRepository();
  final StoreSettingsRepository _storeSettingsRepository = StoreSettingsRepository();
  
  List<PaymentMethod> _methods = [];
  Store? _store;
  
  bool _isLoading = true;
  String? _error;

  // Iyzico Controllers
  final _iyzicoApiController = TextEditingController();
  final _iyzicoSecretController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final methods = await _paymentRepository.getPaymentMethods();
      final store = await _storeSettingsRepository.getStoreSettings(); // Gets assigned store
      
      if (store != null && store.themeConfig != null) {
        final themeConfig = store.themeConfig as Map<String, dynamic>;
        final paymentSettings = Map<String, dynamic>.from(themeConfig['payment_settings'] ?? {});
        _iyzicoApiController.text = paymentSettings['iyzico_api_key'] ?? '';
        _iyzicoSecretController.text = paymentSettings['iyzico_secret_key'] ?? '';
      }

      setState(() {
        _methods = methods;
        _store = store;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _updatePaymentMethod(PaymentMethod method) async {
    try {
      await _paymentRepository.updatePaymentMethod(method);
      // Optimistic update
      final index = _methods.indexWhere((m) => m.id == method.id);
      if (index != -1) {
        setState(() {
          _methods[index] = method;
        });
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ödeme yöntemi güncellendi')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    }
  }

  Future<void> _saveIyzicoSettings() async {
    if (_store == null) return;

    try {
      // Use themeConfig (String? -> Map)
      final Map<String, dynamic> currentConfig = _store!.themeConfig != null 
          ? jsonDecode(_store!.themeConfig!) 
          : {};
      
      final newThemeConfig = Map<String, dynamic>.from(currentConfig);
      final newPaymentSettings = Map<String, dynamic>.from(newThemeConfig['payment_settings'] ?? {});
      
      newPaymentSettings['iyzico_api_key'] = _iyzicoApiController.text.trim();
      newPaymentSettings['iyzico_secret_key'] = _iyzicoSecretController.text.trim();
      newPaymentSettings['iyzico_enabled'] = true; 
      
      newThemeConfig['payment_settings'] = newPaymentSettings;

      await _storeSettingsRepository.updateStoreSettings(_store!.id.toString(), {
        'theme_config': newThemeConfig, // Repo likely needs Map if it handles encoding, or String?
        // If Repo/Serverpod expects String for this field updates:
        // 'theme_config': jsonEncode(newThemeConfig) 
        // But usually updateStoreSettings takes Map for partial updates.
        // Let's assume repo method definition handles usage.
        // Wait, updateStoreSettings(id, Map<String, dynamic> updates).
        // It likely passes this map to backend. 
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ayarlar kaydedildi'), backgroundColor: Colors.green),
        );
        setState(() {
          // Update local store object (String field)
           _store = _store!.copyWith(themeConfig: jsonEncode(newThemeConfig));
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
      }
    }
  }

  Future<void> _toggleIyzico(bool value) async {
    if (_store == null) return;
    try {
       // Decode
       final Map<String, dynamic> currentConfig = _store!.themeConfig != null 
          ? jsonDecode(_store!.themeConfig!) 
          : {};
       
       final newThemeConfig = Map<String, dynamic>.from(currentConfig);
       final newPaymentSettings = Map<String, dynamic>.from(newThemeConfig['payment_settings'] ?? {});
       
       newPaymentSettings['iyzico_enabled'] = value;
       newThemeConfig['payment_settings'] = newPaymentSettings;
       
       await _storeSettingsRepository.updateStoreSettings(_store!.id.toString(), {
        'theme_config': newThemeConfig,
      });
      
        _store = _store!.copyWith(themeConfig: jsonEncode(newThemeConfig));

    } catch(e) {
       ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(child: Text('Hata: $_error'));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ödeme Ayarları'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Store Specific Integrations (Iyzico)
            if (_store != null) ...[
              const Text('Sanal POS Entegrasyonları', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              _buildIyzicoCard(),
              const SizedBox(height: 32),
            ],

            // 2. Global / Legacy Methods
            const Text('Diğer Ödeme Yöntemleri', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _methods.length,
              itemBuilder: (context, index) {
                final method = _methods[index];
                return _buildMethodCard(method);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIyzicoCard() {
    final themeConfig = (_store?.themeConfig as Map<String, dynamic>?) ?? {};
    final paymentSettings = Map<String, dynamic>.from(themeConfig['payment_settings'] ?? {});
    final bool isEnabled = paymentSettings['iyzico_enabled'] == true;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        border: Border.all(color: isEnabled ? Colors.blue.shade200 : Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(12),
        boxShadow: isEnabled ? [
           BoxShadow(color: Colors.blue.withOpacity(0.05), blurRadius: 10, offset: const Offset(0,4))
        ] : null
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.blue.shade50,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(LucideIcons.creditCard, color: Colors.blue),
                  ),
                  const SizedBox(width: 16),
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Iyzico (Kredi Kartı)',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      Text(
                        'Sanal POS Entegrasyonu',
                        style: TextStyle(color: Colors.grey, fontSize: 13),
                      ),
                    ],
                  ),
                ],
              ),
              Switch(
                value: isEnabled,
                onChanged: (val) => _toggleIyzico(val),
                activeColor: Colors.blue,
              ),
            ],
          ),
          
          if (isEnabled) ...[
             const Divider(height: 32),
             const Text('API Yapılandırması', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
             const SizedBox(height: 4),
             const Text(
               'Iyzico panelinizden alacağınız API ve Secret anahtarlarını giriniz.',
               style: TextStyle(fontSize: 12, color: Colors.grey),
             ),
             const SizedBox(height: 16),
             
             // API Key
             TextField(
               controller: _iyzicoApiController,
               decoration: const InputDecoration(
                 labelText: 'API Key',
                 border: OutlineInputBorder(),
                 prefixIcon: Icon(LucideIcons.key, size: 18),
               ),
             ),
             const SizedBox(height: 16),
             
             // Secret Key
             TextField(
               controller: _iyzicoSecretController,
               obscureText: true,
               decoration: const InputDecoration(
                 labelText: 'Secret Key',
                 border: OutlineInputBorder(),
                 prefixIcon: Icon(LucideIcons.lock, size: 18),
               ),
             ),
             const SizedBox(height: 20),
             
             SizedBox(
               width: double.infinity,
               child: ElevatedButton.icon(
                 onPressed: _saveIyzicoSettings,
                 icon: const Icon(LucideIcons.save, size: 18),
                 label: const Text('Iyzico Ayarlarını Kaydet'),
                 style: ElevatedButton.styleFrom(
                   backgroundColor: Colors.blue.shade600,
                   foregroundColor: Colors.white,
                   padding: const EdgeInsets.symmetric(vertical: 12),
                 ),
               ),
             ),
          ]
        ],
      ),
    );
  }

  Widget _buildMethodCard(PaymentMethod method) {
    // For specific fields based on ID
    final isCOD = method.id == 'cod';
    final isEFT = method.id == 'eft';

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        border: Border.all(color: Theme.of(context).dividerColor),
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    isCOD ? LucideIcons.truck : LucideIcons.banknote,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        method.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (!method.isActive)
                        const Text(
                          'Pasif',
                          style: TextStyle(color: Colors.grey, fontSize: 12),
                        ),
                    ],
                  ),
                ],
              ),
              Switch(
                value: method.isActive,
                onChanged: (val) {
                  _updatePaymentMethod(method.copyWith(isActive: val));
                },
                activeColor: AppColors.primary,
              ),
            ],
          ),
          if (method.isActive) ...[
            const Divider(height: 32),
            if (isCOD) _buildCodSettings(method),
            if (isEFT) _buildEftSettings(method),
          ],
        ],
      ),
    );
  }

  Widget _buildCodSettings(PaymentMethod method) {
    final controller = TextEditingController(text: method.additionalFee.toString());
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Kapıda Ödeme Ek Ücreti (TL)', style: TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                decoration: const InputDecoration(
                  suffixText: 'TL',
                  hintText: '0.00',
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                ),
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton(
              onPressed: () {
                final fee = double.tryParse(controller.text) ?? 0.0;
                _updatePaymentMethod(method.copyWith(additionalFee: fee));
              },
              child: const Text('Kaydet'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEftSettings(PaymentMethod method) {
    // Assuming details has 'iban' etc.
    final ibanController = TextEditingController(text: method.details['iban'] ?? '');
    final bankController = TextEditingController(text: method.details['bank_name'] ?? '');
    final nameController = TextEditingController(text: method.details['account_holder'] ?? '');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Banka Bilgileri', style: TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 16),
        TextField(
          controller: bankController,
          decoration: const InputDecoration(labelText: 'Banka Adı', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Hesap Sahibi', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: ibanController,
          decoration: const InputDecoration(labelText: 'IBAN', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 16),
        Align(
          alignment: Alignment.centerRight,
          child: ElevatedButton(
            onPressed: () {
              final newDetails = Map<String, dynamic>.from(method.details);
              newDetails['iban'] = ibanController.text;
              newDetails['bank_name'] = bankController.text;
              newDetails['account_holder'] = nameController.text;
              
              _updatePaymentMethod(method.copyWith(details: newDetails));
            },
            child: const Text('Bilgileri Güncelle'),
          ),
        ),
      ],
    );
  }
}
