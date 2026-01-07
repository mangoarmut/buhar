import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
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
  List<UserInvite> _invites = [];
  Map<String, int> _roleCounts = {};
  bool _isLoading = true;
  bool _isLoadingInvites = false;
  String? _selectedRole;
  String _searchQuery = '';
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUsers();
    _loadInvites();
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

  Future<void> _loadInvites() async {
    setState(() => _isLoadingInvites = true);
    try {
      final items = await _userRepo.getInvites();
      setState(() {
        _invites = items;
        _isLoadingInvites = false;
      });
    } catch (e) {
      if (mounted) {
        setState(() => _isLoadingInvites = false);
        // Silent error or small snackbar?
      }
    }
  }

  Future<void> _deleteInvite(String id) async {
    try {
      await _userRepo.deleteInvite(id);
      _loadInvites();
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Davet silindi')));
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
    }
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
      body: DefaultTabController(
        length: 2,
        child: Column(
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
                          style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blue.shade700)),
                      const Text('Kullanıcılar', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                    ],
                  ),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => _showInviteDialog(),
                        icon: const Icon(LucideIcons.mailPlus, size: 18),
                        label: const Text('Davet Et'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue.shade700,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        icon: const Icon(LucideIcons.refreshCw),
                        onPressed: () {
                          _loadUsers();
                          _loadInvites();
                          _loadRoleCounts();
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Stats & Search
            Expanded(
              child: Column(
                children: [
                   // Clean Tabs
                  Container(
                    height: 48,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: AppColors.lightBorder)),
                    ),
                    child: TabBar(
                      isScrollable: true,
                      indicatorColor: Colors.blue.shade700,
                      indicatorWeight: 2,
                      labelColor: Colors.blue.shade700,
                      unselectedLabelColor: Colors.grey,
                      labelStyle: const TextStyle(fontWeight: FontWeight.w600),
                      tabs: [
                        Tab(text: 'Kullanıcılar (${_users.length})'),
                        Tab(text: 'Bekleyen Davetler (${_invites.length})'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Expanded(
                    child: TabBarView(
                      children: [
                        // Tab 1: Users List
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Role Filters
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
                                    borderSide: BorderSide(color: AppColors.lightBorder),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: AppColors.lightBorder),
                                  ),
                                  filled: true,
                                  fillColor: Colors.white,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                                ),
                                onSubmitted: (value) {
                                  setState(() => _searchQuery = value);
                                  _loadUsers();
                                },
                              ),
                            ),
                            const SizedBox(height: 16),
                            Expanded(child: _isLoading
                              ? const Center(child: CircularProgressIndicator())
                              : _users.isEmpty
                                  ? const Center(child: Text('Kullanıcı bulunamadı'))
                                  : ListView.separated(
                                      padding: const EdgeInsets.all(24),
                                      itemCount: _users.length,
                                      separatorBuilder: (c, i) => const SizedBox(height: 12),
                                      itemBuilder: (context, index) => _buildUserCard(_users[index]),
                                    ),
                            ),
                          ],
                        ),

                        // Tab 2: Invites List
                        _isLoadingInvites 
                          ? const Center(child: CircularProgressIndicator())
                          : _invites.isEmpty
                             ? const Center(child: Text('Bekleyen davet yok'))
                             : ListView.separated(
                                 padding: const EdgeInsets.all(24),
                                 itemCount: _invites.length,
                                 separatorBuilder: (c, i) => const SizedBox(height: 12),
                                 itemBuilder: (context, index) {
                                   final invite = _invites[index];
                                   return Container(
                                     decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(color: AppColors.lightBorder),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(0.02),
                                            blurRadius: 10,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                     ),
                                     child: ListTile(
                                       leading: Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(color: Colors.blue.shade50, borderRadius: BorderRadius.circular(8)),
                                          child: Icon(LucideIcons.mail, color: Colors.blue.shade700, size: 20),
                                       ),
                                       title: Text(invite.email, style: const TextStyle(fontWeight: FontWeight.bold)),
                                       subtitle: Text(
                                         'Rol: ${_getRoleLabel(invite.role)} • Tarih: ${invite.createdAt.day}.${invite.createdAt.month}.${invite.createdAt.year}',
                                         style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                                       ),
                                       trailing: IconButton(
                                         icon: const Icon(LucideIcons.trash2, color: Colors.red, size: 20),
                                         onPressed: () => _deleteInvite(invite.id),
                                       ),
                                     ),
                                   );
                                 },
                               ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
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
      backgroundColor: Colors.white,
      selectedColor: color.withOpacity(0.9),
      labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black87),
      checkmarkColor: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: isSelected ? Colors.transparent : AppColors.lightBorder),
      ),
    );
  }

  Widget _buildUserCard(Profile user) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Avatar
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [_getRoleColor(user.role).shade300, _getRoleColor(user.role).shade600],
                ),
              ),
              child: Center(
                child: Text(
                  user.initials,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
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
                      Icon(LucideIcons.mail, size: 14, color: Colors.grey.shade400),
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
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getRoleColor(user.role).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: _getRoleColor(user.role).withOpacity(0.2)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(_getRoleIcon(user.role), size: 12, color: _getRoleColor(user.role)),
                      const SizedBox(width: 6),
                      Text(
                        _getRoleLabel(user.role),
                        style: TextStyle(
                          color: _getRoleColor(user.role),
                          fontWeight: FontWeight.w600,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                InkWell(
                  onTap: () => _showRoleChangeDialog(user),
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Row(
                      children: [
                         Icon(LucideIcons.settings, size: 14, color: Colors.grey.shade400),
                         const SizedBox(width: 4),
                         Text('Düzenle', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                      ],
                    ),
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

  void _showInviteDialog() {
    final emailCtrl = TextEditingController();
    String selectedRole = 'store_admin';
    String? selectedStoreId;
    bool isSending = false;

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text('Kullanıcı Davet Et'),
            content: SizedBox(
              width: 400,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                   const Text('Davet edilecek kişinin e-posta adresi:', style: TextStyle(fontSize: 12)),
                   const SizedBox(height: 8),
                   TextField(
                     controller: emailCtrl,
                     decoration: const InputDecoration(
                       labelText: 'E-posta',
                       border: OutlineInputBorder(),
                       prefixIcon: Icon(LucideIcons.mail),
                     ),
                   ),
                   const SizedBox(height: 16),
                   
                   const Text('Atanacak Rol:', style: TextStyle(fontSize: 12)),
                   DropdownButtonFormField<String>(
                     value: selectedRole,
                     decoration: const InputDecoration(border: OutlineInputBorder()),
                     items: const [
                       DropdownMenuItem(value: 'super_admin', child: Text('Süper Admin')),
                       DropdownMenuItem(value: 'store_admin', child: Text('Mağaza Yöneticisi')),
                       DropdownMenuItem(value: 'editor', child: Text('Editör')),
                       DropdownMenuItem(value: 'support', child: Text('Destek')),
                     ],
                     onChanged: (val) {
                       setDialogState(() {
                         selectedRole = val!;
                         if (selectedRole == 'super_admin' || selectedRole == 'support') {
                           selectedStoreId = null;
                         }
                       });
                     },
                   ),
                   
                   if (selectedRole == 'store_admin' || selectedRole == 'editor') ...[
                     const SizedBox(height: 16),
                     const Text('Atanacak Mağaza:', style: TextStyle(fontSize: 12)),
                     if (_stores.isEmpty)
                        const Text('Mağaza bulunamadı.', style: TextStyle(color: Colors.red))
                     else
                       DropdownButtonFormField<String>(
                         value: selectedStoreId,
                         decoration: const InputDecoration(border: OutlineInputBorder()),
                         hint: const Text('Mağaza Seçin'),
                         items: _stores.map((s) => DropdownMenuItem<String>(value: s['id'], child: Text(s['name']))).toList(),
                         onChanged: (val) => setDialogState(() => selectedStoreId = val),
                       ),
                   ],
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
              ElevatedButton(
                onPressed: isSending ? null : () async {
                  if (emailCtrl.text.isEmpty) return;
                  if ((selectedRole == 'store_admin' || selectedRole == 'editor') && selectedStoreId == null) {
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen bir mağaza seçin')));
                    return;
                  }
                  
                  setDialogState(() => isSending = true);
                  try {
                    await _userRepo.createInvite(emailCtrl.text.trim(), selectedRole, storeId: selectedStoreId);
                    if (context.mounted) {
                      Navigator.pop(context);
                      _loadInvites();
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Davet gönderildi')));
                    }
                  } catch (e) {
                    setDialogState(() => isSending = false); // Error state
                     // Show error snackbar? context might be dialog context or parent.
                  }
                },
                child: isSending ? const CircularProgressIndicator() : const Text('Davet Gönder'),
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
