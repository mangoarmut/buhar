import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:developer';

class NotificationProvider with ChangeNotifier {
  final _supabase = Supabase.instance.client;
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<Map<String, dynamic>> _notifications = [];
  List<Map<String, dynamic>> get notifications => _notifications;

  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  bool _isSoundEnabled = true;
  bool get isSoundEnabled => _isSoundEnabled;

  NotificationProvider() {
    _loadSettings();
    _fetchNotifications();
    _subscribeToNotifications();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _isSoundEnabled = prefs.getBool('notification_sound_enabled') ?? true;
    notifyListeners();
  }

  Future<void> toggleSound(bool value) async {
    _isSoundEnabled = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('notification_sound_enabled', value);
    notifyListeners();
  }

  Future<void> _fetchNotifications() async {
    _isLoading = true;
    notifyListeners();

    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final data = await _supabase
          .from('in_app_notifications')
          .select()
          .eq('user_id', user.id)
          .order('created_at', ascending: false)
          .limit(50);

      _notifications = List<Map<String, dynamic>>.from(data);
      _calculateUnreadCount();
    } catch (e) {
      log('Error fetching notifications: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _calculateUnreadCount() {
    _unreadCount = _notifications.where((n) => n['is_read'] == false).length;
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      // Optimistic update
      final index = _notifications.indexWhere((n) => n['id'] == notificationId);
      if (index != -1) {
        _notifications[index]['is_read'] = true;
        _calculateUnreadCount();
        notifyListeners();
      }

      await _supabase
          .from('in_app_notifications')
          .update({'is_read': true})
          .eq('id', notificationId);
    } catch (e) {
      log('Error marking notification as read: $e');
      // Revert if needed? usually not critical for read status
    }
  }

  Future<void> markAllAsRead() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      // Optimistic
      for (var n in _notifications) {
        n['is_read'] = true;
      }
      _calculateUnreadCount();
      notifyListeners();

      await _supabase
          .from('in_app_notifications')
          .update({'is_read': true})
          .eq('user_id', user.id)
          .eq('is_read', false);
    } catch (e) {
      log('Error marking all as read: $e');
    }
  }

  void _subscribeToNotifications() {
    final user = _supabase.auth.currentUser;
    if (user == null) return;

    _supabase
        .channel('public:in_app_notifications')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'in_app_notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: user.id,
          ),
          callback: (payload) {
            log('Realtime notification received: ${payload.newRecord}');
            _handleNewNotification(payload.newRecord);
          },
        )
        .subscribe();
  }

  void _handleNewNotification(Map<String, dynamic> newRecord) {
    _notifications.insert(0, newRecord);
    _calculateUnreadCount();
    notifyListeners();

    if (_isSoundEnabled) {
      _playSound();
    }
  }

  Future<void> _playSound() async {
    try {
      // Ensure you have a sound file in assets/sounds/notification.mp3
      // Or use a default system sound if possible (audioplayers usually needs asset or url)
      // For now, let's assume we will add 'assets/sounds/notification.mp3'
      // Or user requested "Short Beep".
      
      // Source: URL or Asset. 
      // Let's use a public sound URL for simplicity if asset not present
      // or try to load from asset.
      
      // Beep sound
       await _audioPlayer.play(AssetSource('sounds/notification.mp3'));
    } catch (e) {
      log('Error playing sound: $e');
    }
  }
}
