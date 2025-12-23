import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../models/review.dart';
import '../repositories/review_repository.dart';
import '../theme/theme_provider.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider.dart';

class ReviewsScreen extends StatefulWidget {
  const ReviewsScreen({super.key});

  @override
  State<ReviewsScreen> createState() => _ReviewsScreenState();
}

class _ReviewsScreenState extends State<ReviewsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _reviewRepo = ReviewRepository();
  bool _isLoading = true;
  
  List<Review> _pendingReviews = [];
  List<Review> _approvedReviews = [];
  List<Review> _rejectedReviews = [];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadReviews();
  }
  
  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadReviews() async {
    setState(() => _isLoading = true);
    try {
      final storeId = Provider.of<UserProvider>(context, listen: false).assignedStoreId;
      final pending = await _reviewRepo.getReviews(status: 'pending', storeId: storeId);
      final approved = await _reviewRepo.getReviews(status: 'approved', storeId: storeId);
      final rejected = await _reviewRepo.getReviews(status: 'rejected', storeId: storeId);

      if (mounted) {
        setState(() {
          _pendingReviews = pending;
          _approvedReviews = approved;
          _rejectedReviews = rejected;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _updateStatus(Review review, String newStatus) async {
    try {
      await _reviewRepo.updateStatus(review.id, newStatus);
      _loadReviews(); // Reload to move lists
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(newStatus == 'approved' ? 'Yorum onaylandı' : 'Yorum reddedildi'),
            backgroundColor: newStatus == 'approved' ? Colors.green : Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
    }
  }

  Future<void> _deleteReview(Review review) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Yorumu Sil?'),
        content: const Text('Bu işlem geri alınamaz.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('İptal')),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Sil'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _reviewRepo.deleteReview(review.id);
      _loadReviews();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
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
                    Text('E-TİCARET',
                        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.indigo.shade400)),
                    const Text('Değerlendirmeler', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  ],
                ),
                ElevatedButton.icon(
                  onPressed: () async {
                    await _reviewRepo.createTestReview();
                    _loadReviews();
                  },
                  icon: const Icon(LucideIcons.flaskConical, size: 18),
                  label: const Text('Test Verisi Ekle'),
                ),
              ],
            ),
          ),
          
          // Tabs
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: Theme.of(context).dividerColor)),
            ),
            child: TabBar(
              controller: _tabController,
              isScrollable: true,
              labelColor: AppColors.primary,
              unselectedLabelColor: Colors.grey,
              indicatorColor: AppColors.primary,
              tabs: [
                Tab(text: 'Bekleyen (${_pendingReviews.length})'),
                Tab(text: 'Onaylanan (${_approvedReviews.length})'),
                Tab(text: 'Reddedilen (${_rejectedReviews.length})'),
              ],
            ),
          ),

          // Content
          Expanded(
             child: _isLoading 
                 ? const Center(child: CircularProgressIndicator()) 
                 : TabBarView(
                     controller: _tabController,
                     children: [
                       _buildReviewList(_pendingReviews, showActions: true),
                       _buildReviewList(_approvedReviews),
                       _buildReviewList(_rejectedReviews),
                     ],
                   ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewList(List<Review> reviews, {bool showActions = false}) {
    if (reviews.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.messageSquare, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text('Kayıt bulunamadı', style: TextStyle(color: Colors.grey.shade500)),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(24),
      itemCount: reviews.length,
      separatorBuilder: (c, i) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final review = reviews[index];
        return Card(
           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
           child: Padding(
             padding: const EdgeInsets.all(16),
             child: Column(
               crossAxisAlignment: CrossAxisAlignment.start,
               children: [
                 Row(
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                     Row(
                       children: [
                         CircleAvatar(
                           radius: 16,
                           backgroundImage: review.user?.avatarUrl != null ? NetworkImage(review.user!.avatarUrl!) : null,
                           child: review.user?.avatarUrl == null ? Text(review.user?.initials ?? 'U') : null,
                         ),
                         const SizedBox(width: 12),
                         Column(
                           crossAxisAlignment: CrossAxisAlignment.start,
                           children: [
                             Text(review.user?.fullName ?? review.customerName ?? 'Bilinmeyen Kullanıcı', style: const TextStyle(fontWeight: FontWeight.bold)),
                             Text(review.productName ?? 'Bilinmeyen Ürün', style: TextStyle(fontSize: 12, color: Colors.grey.shade600)),
                           ],
                         ),
                       ],
                     ),
                     Row(
                      children: List.generate(5, (i) => Icon(
                        i < review.rating ? LucideIcons.star : LucideIcons.star,
                        size: 16,
                        color: i < review.rating ? Colors.amber : Colors.grey.shade300,
                      )),
                     )
                   ],
                 ),
                 const SizedBox(height: 12),
                 Text(review.comment ?? '', style: const TextStyle(fontSize: 14)),
                 const SizedBox(height: 16),
                 Row(
                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
                   children: [
                     Text(
                       review.createdAt?.toString().substring(0, 16) ?? '',
                       style: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                     ),
                     Row(
                       children: [
                         if (showActions) ...[
                           OutlinedButton.icon(
                             onPressed: () => _updateStatus(review, 'rejected'),
                             icon: const Icon(LucideIcons.x, size: 16),
                             label: const Text('Reddet'),
                             style: OutlinedButton.styleFrom(
                               foregroundColor: Colors.red,
                               side: BorderSide(color: Colors.red.withOpacity(0.5)),
                             ),
                           ),
                           const SizedBox(width: 8),
                           ElevatedButton.icon(
                             onPressed: () => _updateStatus(review, 'approved'),
                             icon: const Icon(LucideIcons.check, size: 16),
                             label: const Text('Onayla'),
                             style: ElevatedButton.styleFrom(
                               backgroundColor: Colors.green,
                               foregroundColor: Colors.white,
                             ),
                           ),
                         ] else ...[
                            IconButton(
                              icon: const Icon(LucideIcons.trash2, size: 18, color: Colors.red),
                              onPressed: () => _deleteReview(review),
                              tooltip: 'Sil',
                            ),
                         ],
                       ],
                     ),
                   ],
                 ),
               ],
             ),
           ),
        );
      },
    );
  }
}
