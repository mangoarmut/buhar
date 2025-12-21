import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/payment_method.dart';
import '../repositories/payment_repository.dart';
import '../theme/theme_provider.dart';

class PaymentSettingsScreen extends StatefulWidget {
  const PaymentSettingsScreen({super.key});

  @override
  State<PaymentSettingsScreen> createState() => _PaymentSettingsScreenState();
}

class _PaymentSettingsScreenState extends State<PaymentSettingsScreen> {
  final PaymentRepository _repository = PaymentRepository();
  List<PaymentMethod> _methods = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMethods();
  }

  Future<void> _loadMethods() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final methods = await _repository.getPaymentMethods();
      setState(() {
        _methods = methods;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  Future<void> _updateMethod(PaymentMethod method) async {
    try {
      await _repository.updatePaymentMethod(method);
      // Optimistic update or reload
      final index = _methods.indexWhere((m) => m.id == method.id);
      if (index != -1) {
        setState(() {
          _methods[index] = method;
        });
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ayarlar kaydedildi')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Hata: $e')),
      );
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
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: _methods.length,
        itemBuilder: (context, index) {
          final method = _methods[index];
          return _buildMethodCard(method);
        },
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
                    isCOD ? Icons.local_shipping : Icons.account_balance,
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
                  _updateMethod(method.copyWith(isActive: val));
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
                ),
              ),
            ),
            const SizedBox(width: 16),
            ElevatedButton(
              onPressed: () {
                final fee = double.tryParse(controller.text) ?? 0.0;
                _updateMethod(method.copyWith(additionalFee: fee));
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
          decoration: const InputDecoration(labelText: 'Banka Adı'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: nameController,
          decoration: const InputDecoration(labelText: 'Hesap Sahibi'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: ibanController,
          decoration: const InputDecoration(labelText: 'IBAN'),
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
              
              _updateMethod(method.copyWith(details: newDetails));
            },
            child: const Text('Bilgileri Güncelle'),
          ),
        ),
      ],
    );
  }
}
