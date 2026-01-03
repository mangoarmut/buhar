import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:lucide_icons/lucide_icons.dart';

class StoresScreen extends StatefulWidget {
  const StoresScreen({super.key});

  @override
  State<StoresScreen> createState() => _StoresScreenState();
}

class _StoresScreenState extends State<StoresScreen> {
  bool _isLoading = true;
  List<Map<String, dynamic>> _stores = [];

  @override
  void initState() {
    super.initState();
    _fetchStores();
  }

  Future<void> _fetchStores() async {
    try {
      final response = await Supabase.instance.client
          .from('stores')
          .select('*')
          .order('created_at');
      
      if (mounted) {
        setState(() {
          _stores = List<Map<String, dynamic>>.from(response);
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e')),
        );
        setState(() => _isLoading = false);
      }
    }
  }


  Future<void> _createStore(String name, String domain, String slug, String themeCode, String bucketName, String cdnUrl) async {
    try {
      await Supabase.instance.client.from('stores').insert({
        'name': name,
        'domain': domain,
        'slug': slug,
        'theme_code': themeCode,
        'r2_bucket_name': bucketName.isNotEmpty ? bucketName : null,
        'r2_public_url': cdnUrl.isNotEmpty ? cdnUrl : null,
      });
      _fetchStores();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mağaza oluşturuldu'), backgroundColor: Colors.green),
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

  Future<void> _updateStore(String id, String name, String domain, String themeCode, String bucketName, String cdnUrl) async {
    try {
      await Supabase.instance.client.from('stores').update({
        'name': name,
        'domain': domain,
        'theme_code': themeCode,
        'r2_bucket_name': bucketName.isNotEmpty ? bucketName : null,
        'r2_public_url': cdnUrl.isNotEmpty ? cdnUrl : null,
      }).eq('id', id);
      _fetchStores();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Mağaza güncellendi'), backgroundColor: Colors.green),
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

  void _showStoreDialog({Map<String, dynamic>? store}) {
    final isEditing = store != null;
    final nameController = TextEditingController(text: store?['name'] ?? '');
    final domainController = TextEditingController(text: store?['domain'] ?? '');
    final slugController = TextEditingController(text: store?['slug'] ?? '');
    final themeController = TextEditingController(text: store?['theme_code'] ?? 'hlw');
    final bucketController = TextEditingController(text: store?['r2_bucket_name'] ?? '');
    final cdnController = TextEditingController(text: store?['r2_public_url'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Mağaza Düzenle' : 'Yeni Mağaza'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Mağaza Adı'),
                onChanged: (value) {
                  if (!isEditing) {
                    slugController.text = value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
                  }
                },
              ),
              const SizedBox(height: 12),
              TextField(
                controller: domainController,
                decoration: const InputDecoration(labelText: 'Domain (Opsiyonel)'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: slugController,
                decoration: const InputDecoration(labelText: 'Slug (Benzersiz Kod)'),
                enabled: !isEditing, // Lock slug on edit for safety
              ),
              const SizedBox(height: 12),
              TextField(
                controller: themeController,
                decoration: const InputDecoration(labelText: 'Tema Kodu'),
              ),
              const SizedBox(height: 24),
              const Text('Cloudflare R2 Yapılandırması', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
              const SizedBox(height: 8),
              TextField(
                controller: bucketController,
                decoration: const InputDecoration(
                  labelText: 'R2 Bucket Name',
                  hintText: 'hlw-images',
                  helperText: 'Cloudflare R2 bucket adı',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: cdnController,
                decoration: const InputDecoration(
                  labelText: 'CDN Public URL',
                  hintText: 'https://cdn.hlwlikit.com',
                  helperText: 'R2 bucket için public URL (pub-xxx.r2.dev veya custom domain)',
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  '💡 Platform R2 API keys .env dosyasında tanımlıdır. Burada sadece bucket ve CDN URL belirtilir.',
                  style: TextStyle(fontSize: 11, color: Colors.black54),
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
            onPressed: () {
              Navigator.pop(context);
              if (isEditing) {
                _updateStore(
                  store['id'],
                  nameController.text,
                  domainController.text,
                  themeController.text,
                  bucketController.text,
                  cdnController.text,
                );
              } else {
                _createStore(
                  nameController.text,
                  domainController.text,
                  slugController.text,
                  themeController.text,
                  bucketController.text,
                  cdnController.text,
                );
              }
            },
            child: const Text('Kaydet'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Mağazalar',
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                ElevatedButton.icon(
                  onPressed: () => _showStoreDialog(),
                  icon: const Icon(LucideIcons.plus),
                  label: const Text('Yeni Mağaza'),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 400,
                  mainAxisExtent: 180,
                  crossAxisSpacing: 24,
                  mainAxisSpacing: 24,
                ),
                itemCount: _stores.length,
                itemBuilder: (context, index) {
                  final store = _stores[index];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.blue.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(LucideIcons.store, color: Colors.blue),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  store['name'] ?? 'Mağaza',
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text('Domain: ${store['domain'] ?? '-'}'),
                          Text('Slug: ${store['slug'] ?? '-'}'),
                          if (store['r2_bucket_name'] != null)
                            Text('R2 Bucket: ${store['r2_bucket_name']}', style: const TextStyle(fontSize: 12, color: Colors.blue)),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () => _showStoreDialog(store: store), 
                                child: const Text('Düzenle'),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

