import '../widgets/widgets.dart';
import '../theme/app_colors.dart';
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
            Icon(LucideIcons.messageSquare, size: 64, color: AppColors.slate300),
            const SizedBox(height: 16),
            const Text('Kayıt bulunamadı', style: TextStyle(color: AppColors.slate500)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      itemCount: reviews.length,
      itemBuilder: (context, index) {
        final review = reviews[index];
        return AdminListTile(
           leading: Container(
             width: 40, height: 40,
             decoration: const BoxDecoration(color: AppColors.slate100, shape: BoxShape.circle),
             child: review.user?.avatarUrl != null 
                ? ClipOval(child: Image.network(review.user!.avatarUrl!, fit: BoxFit.cover))
                : Center(child: Text(review.user?.initials ?? 'U', style: const TextStyle(fontWeight: FontWeight.bold))),
           ),
           
           title: Text(review.user?.fullName ?? review.customerName ?? 'Bilinmeyen Kullanıcı'),
           
           subtitle: Column(
             crossAxisAlignment: CrossAxisAlignment.start,
             children: [
               Text(review.productName ?? 'Bilinmeyen Ürün', style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
               const SizedBox(height: 4),
               Row(
                 children: List.generate(5, (i) => Icon(
                   LucideIcons.star,
                   size: 14,
                   color: i < review.rating ? Colors.amber : AppColors.lightBorder,
                 )),
               ),
               if (review.comment != null && review.comment!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(review.comment!, style: const TextStyle(fontSize: 13, color: AppColors.slate700)),
               ],
             ],
           ),
           
           trailing: Text(
              review.createdAt?.toString().substring(0, 16) ?? '',
              style: const TextStyle(color: AppColors.slate400, fontSize: 11),
           ),
           
           actions: showActions ? [
               OutlinedButton.icon(
                 onPressed: () => _updateStatus(review, 'rejected'),
                 icon: const Icon(LucideIcons.x, size: 14),
                 label: const Text('Reddet', style: TextStyle(fontSize: 12)),
                 style: OutlinedButton.styleFrom(
                   foregroundColor: Colors.red,
                   side: BorderSide(color: Colors.red.withOpacity(0.5)),
                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                 ),
               ),
               ElevatedButton.icon(
                 onPressed: () => _updateStatus(review, 'approved'),
                 icon: const Icon(LucideIcons.check, size: 14),
                 label: const Text('Onayla', style: TextStyle(fontSize: 12)),
                 style: ElevatedButton.styleFrom(
                   backgroundColor: Colors.green,
                   foregroundColor: Colors.white,
                   padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                 ),
               ),
           ] : [
              IconButton(
                icon: Icon(LucideIcons.trash2, size: 18, color: Colors.red.shade400),
                onPressed: () => _deleteReview(review),
                tooltip: 'Sil',
              ),
           ],
        );
      },
    );
  }
}
