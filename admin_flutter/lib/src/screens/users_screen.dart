import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../repositories/repositories.dart';
import '../models/models.dart';

class UsersScreen extends StatefulWidget {
  const UsersScreen({super.key});

  @override
  State<UsersScreen> createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final _userRepo = UserRepository();
  
  List<Profile> _users = [];
  Map<String, int> _roleCounts = {};
  bool _isLoading = true;
  String? _selectedRole;
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _loadRoleCounts();
    _loadStores();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadUsers() async {
    setState(() => _isLoading = true);
    try {
      final users = await _userRepo.getProfiles(
        search: _searchQuery.isNotEmpty ? _searchQuery : null,
        role: _selectedRole,
      );
      setState(() {
        _users = users;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _loadRoleCounts() async {
    final counts = await _userRepo.getRoleCounts();
    setState(() => _roleCounts = counts);
  }

  // ... inside _UsersScreenState
  List<Map<String, dynamic>> _stores = [];

  // Duplicate initState removed.


  Future<void> _loadStores() async {
    try {
      final response = await Supabase.instance.client
          .from('stores')
          .select('id, name')
          .order('name');
      setState(() {
        _stores = List<Map<String, dynamic>>.from(response);
      });
    } catch (e) {
      debugPrint('Error loading stores: $e');
    }
  }

  // ... dispose ...

  // ... _loadUsers ...

  // ... _loadRoleCounts ...

  Future<void> _updateUserRole(String userId, String newRole, [String? storeId]) async {
    try {
      await _userRepo.updateRole(userId, newRole, storeId: storeId);
      _loadUsers();
      _loadRoleCounts();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rol ve Mağaza güncellendi'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: ${e.toString()}'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Color _getRoleColor(String role) {
    switch (role) {
      case 'super_admin': return Colors.red;
      case 'store_admin': return Colors.orange;
      case 'editor': return Colors.blue;
      case 'support': return Colors.green;
      default: return Colors.grey;
    }
  }

  IconData _getRoleIcon(String role) {
    switch (role) {
      case 'super_admin': return LucideIcons.shield;
      case 'store_admin': return LucideIcons.store;
      case 'editor': return LucideIcons.pencil;
      case 'support': return LucideIcons.headphones;
      default: return LucideIcons.user;
    }
  }

  String _getRoleLabel(String role) {
    switch (role) {
      case 'super_admin': return 'Süper Admin';
      case 'store_admin': return 'Mağaza Yöneticisi';
      case 'editor': return 'Editör';
      case 'support': return 'Destek';
      default: return role;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('KULLANICI YÖNETİMİ',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.red.shade400)),
                    const Text('Kullanıcılar', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(LucideIcons.refreshCw),
                      onPressed: () {
                        _loadUsers();
                        _loadRoleCounts();
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Role Stats
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _buildRoleChip('Tümü', null, _roleCounts.values.fold(0, (a, b) => a + b)),
                _buildRoleChip('Süper Admin', 'super_admin', _roleCounts['super_admin'] ?? 0),
                _buildRoleChip('Mağaza Yön.', 'store_admin', _roleCounts['store_admin'] ?? 0),
                _buildRoleChip('Editör', 'editor', _roleCounts['editor'] ?? 0),
                _buildRoleChip('Destek', 'support', _roleCounts['support'] ?? 0),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Search
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Kullanıcı ara (isim veya e-posta)...',
                prefixIcon: const Icon(LucideIcons.search, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                fillColor: Theme.of(context).cardColor,
                contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              onSubmitted: (value) {
                setState(() => _searchQuery = value);
                _loadUsers();
              },
            ),
          ),

          const SizedBox(height: 16),

          // Users List
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _users.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(LucideIcons.users, size: 64, color: Colors.grey.shade400),
                            const SizedBox(height: 16),
                            Text('Kullanıcı bulunamadı', style: TextStyle(color: Colors.grey.shade500)),
                          ],
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadUsers,
                        child: ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 24),
                          itemCount: _users.length,
                          itemBuilder: (context, index) => _buildUserCard(_users[index]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleChip(String label, String? role, int count) {
    final isSelected = _selectedRole == role;
    final color = role != null ? _getRoleColor(role) : Colors.grey;
    
    return FilterChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (role != null) ...[
            Icon(_getRoleIcon(role), size: 14, color: isSelected ? Colors.white : color),
            const SizedBox(width: 6),
          ],
          Text('$label ($count)'),
        ],
      ),
      selected: isSelected,
      onSelected: (selected) {
        setState(() => _selectedRole = selected ? role : null);
        _loadUsers();
      },
      backgroundColor: Theme.of(context).cardColor,
      selectedColor: color.withOpacity(0.8),
      labelStyle: TextStyle(color: isSelected ? Colors.white : null),
      checkmarkColor: Colors.white,
    );
  }

  Widget _buildUserCard(Profile user) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [_getRoleColor(user.role).shade300, _getRoleColor(user.role).shade600],
                ),
              ),
              child: Center(
                child: Text(
                  user.initials,
                  style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(width: 16),
            
            // User Info
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.fullName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(LucideIcons.mail, size: 14, color: Colors.grey.shade500),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          user.email ?? '-',
                          style: TextStyle(color: Colors.grey.shade500, fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Role Badge & Change Button
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getRoleColor(user.role).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_getRoleIcon(user.role), size: 14, color: _getRoleColor(user.role)),
                      const SizedBox(width: 6),
                      Text(
                        _getRoleLabel(user.role),
                        style: TextStyle(
                          color: _getRoleColor(user.role),
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () => _showRoleChangeDialog(user),
                  icon: const Icon(LucideIcons.userCog, size: 14),
                  label: const Text('Rol Değiştir', style: TextStyle(fontSize: 12)),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    backgroundColor: Colors.grey.withOpacity(0.1),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showRoleChangeDialog(Profile user) {
    String selectedRole = user.role;
    String? selectedStoreId = user.assignedStoreId;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          // If switching to Super Admin, clear store.
          if (selectedRole == 'super_admin') {
            selectedStoreId = null;
          }

          return AlertDialog(
            title: Row(
              children: [
                const Icon(LucideIcons.userCog),
                const SizedBox(width: 12),
                const Text('Rol ve Mağaza'),
              ],
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${user.fullName} için yeni rol seçin:',
                      style: TextStyle(color: Colors.grey.shade600)),
                  const SizedBox(height: 16),
                  ...['super_admin', 'store_admin', 'editor', 'support'].map((role) {
                    return RadioListTile<String>(
                      title: Row(
                        children: [
                          Icon(_getRoleIcon(role), size: 18, color: _getRoleColor(role)),
                          const SizedBox(width: 12),
                          Text(_getRoleLabel(role)),
                        ],
                      ),
                      value: role,
                      groupValue: selectedRole,
                      activeColor: _getRoleColor(role),
                      onChanged: (value) {
                        setDialogState(() {
                          selectedRole = value!;
                          // If moving away from multi-tenant roles, clear store
                          if (selectedRole == 'super_admin' || selectedRole == 'support') {
                             selectedStoreId = null;
                          } else if (selectedStoreId == null && _stores.isNotEmpty) {
                             // Auto-pick first store if entering multi-tenant role? Optional.
                             // Better to force user to pick.
                          }
                        });
                      },
                    );
                  }),
                  
                  if (selectedRole == 'store_admin' || selectedRole == 'editor') ...[
                    const Divider(),
                    const Text('Mağaza Ataması', style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    if (_stores.isEmpty)
                      const Text('Hiç mağaza bulunamadı.', style: TextStyle(color: Colors.red))
                    else
                      DropdownButtonFormField<String>(
                        value: selectedStoreId,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          labelText: 'Mağaza Seçin',
                        ),
                        items: _stores.map((store) {
                          return DropdownMenuItem<String>(
                            value: store['id'],
                            child: Text(store['name']),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedStoreId = value;
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      // Explanation
                       Text(
                        selectedRole == 'store_admin' 
                            ? 'Bu kullanıcı seçilen mağazanın tüm verilerini yönetebilecek.'
                            : 'Bu kullanıcı sadece seçilen mağazanın verilerini düzenleyebilecek.',
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                       ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('İptal'),
              ),
              ElevatedButton(
                onPressed: (selectedRole != user.role || selectedStoreId != user.assignedStoreId)
                    ? () {
                        if ((selectedRole == 'store_admin' || selectedRole == 'editor') && selectedStoreId == null) {
                           // Warn or prevent if store is required? 
                           // Let's allow null for "floating" editors if design permits, but usually strict requires store.
                           // For now, let's warn but proceed or maybe prevent?
                           // Let's prevent.
                           return; 
                        }
                        
                        Navigator.pop(context);
                        _updateUserRole(user.id, selectedRole, selectedStoreId);
                      }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                ),
                child: const Text('Kaydet'),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Extension to get shade colors
extension on Color {
  Color get shade300 => HSLColor.fromColor(this).withLightness(0.6).toColor();
  Color get shade600 => HSLColor.fromColor(this).withLightness(0.4).toColor();
}
