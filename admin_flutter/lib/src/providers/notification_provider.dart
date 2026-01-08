import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:developer';
import '../repositories/notification_repository.dart';
import '../models/notification.dart';

class NotificationProvider with ChangeNotifier {
  final NotificationRepository _repository = NotificationRepository();
  final AudioPlayer _audioPlayer = AudioPlayer();

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  List<NotificationItem> _notifications = [];
  List<NotificationItem> get notifications => _notifications;

  int _unreadCount = 0;
  int get unreadCount => _unreadCount;

  bool _isSoundEnabled = true;
  bool get isSoundEnabled => _isSoundEnabled;

  NotificationProvider() {
    _loadSettings();
    _fetchNotifications();
    // _subscribeToNotifications(); // TODO: Serverpod Streaming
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
      // Fetch notifications
      _notifications = await _repository.getNotifications();
      _calculateUnreadCount();
      
      // Also fetch unread count explicitly if needed, but above covers it if we get all recent.
       // _unreadCount = await _repository.getUnreadCount();
    } catch (e) {
      log('Error fetching notifications: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void _calculateUnreadCount() {
    _unreadCount = _notifications.where((n) => !n.isRead).length;
  }

  Future<void> markAsRead(String notificationId) async {
    try {
      // Optimistic update
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        // Need to create copy since NotificationItem is likely final? Model check: fields are final.
        // If not, we can construct new.
        final old = _notifications[index];
        _notifications[index] = NotificationItem(
          id: old.id,
          title: old.title,
          message: old.message,
          type: old.type,
          isRead: true,
          createdAt: old.createdAt,
        );
        _calculateUnreadCount();
        notifyListeners();
      }

      await _repository.markAsRead(notificationId);
    } catch (e) {
      log('Error marking notification as read: $e');
    }
  }

  Future<void> markAllAsRead() async {
    try {
      // Optimistic
      for (int i = 0; i < _notifications.length; i++) {
        final old = _notifications[i];
         if (!old.isRead) {
            _notifications[i] = NotificationItem(
              id: old.id,
              title: old.title,
              message: old.message,
              type: old.type,
              isRead: true,
              createdAt: old.createdAt,
            );
         }
      }
      _calculateUnreadCount();
      notifyListeners();

      await _repository.markAllAsRead();
    } catch (e) {
      log('Error marking all as read: $e');
    }
  }

  /*
  void _subscribeToNotifications() {
     // TODO: Implement Serverpod Streaming or Polling
  }
  */

  Future<void> _playSound() async {
    try {
       await _audioPlayer.play(AssetSource('sounds/notification.mp3'));
    } catch (e) {
      log('Error playing sound: $e');
    }
  }
  
  // Helper to manually trigger refresh (e.g. from FCM foreground handler)
  Future<void> refresh() => _fetchNotifications();
}
