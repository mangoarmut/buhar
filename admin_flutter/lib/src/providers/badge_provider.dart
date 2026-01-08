import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../repositories/message_repository.dart';
import '../repositories/order_repository.dart';
import '../repositories/review_repository.dart';

class BadgeProvider extends ChangeNotifier {
  final _messageRepo = MessageRepository();
  final _orderRepo = OrderRepository();
  final _reviewRepo = ReviewRepository();

  int _unreadMessages = 0;
  int _pendingOrders = 0;
  int _pendingReviews = 0;

  int get unreadMessages => _unreadMessages;
  int get pendingOrders => _pendingOrders;
  int get pendingReviews => _pendingReviews;
  
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  RealtimeChannel? _subscription;

  BadgeProvider() {
    subscribeToChanges();
    loadCounts();
  }

  void subscribeToChanges() {
    _subscription = Supabase.instance.client
        .channel('admin_badges')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'orders',
          callback: (payload) => loadCounts(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'contact_messages',
          callback: (payload) => loadCounts(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'reviews',
          callback: (payload) => loadCounts(),
        )
        .subscribe();
  }

  @override
  void dispose() {
    _subscription?.unsubscribe();
    super.dispose();
  }

  Future<void> loadCounts({String? storeId}) async {
    // Avoid loading state flickering for every update, just fetch quietly
    // _isLoading = true; 
    // notifyListeners();
    
    try {
      final results = await Future.wait([
        _messageRepo.getUnreadCount(storeId: storeId),
        _orderRepo.getCount(status: 'pending', storeId: int.tryParse(storeId ?? "0")), 
        _reviewRepo.getCount(status: 'pending', storeId: storeId),
      ]);
      
      _unreadMessages = results[0];
      _pendingOrders = results[1];
      _pendingReviews = results[2];
      
      notifyListeners();
    } catch (e) {
      debugPrint('Badge Load Error: $e');
    }
  }
}
