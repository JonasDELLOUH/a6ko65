

import '../models/notification.dart';
import '../services/notification_service.dart';

class NotificationRepository {
  final NotificationService _notificationService = NotificationService();

  // Get notifications with an optional filter
  Future<List<Notifications>> getNotifications(String email) async {
    try {
      Map<String, dynamic> filtre = {
        'email': email,
      };
      return await _notificationService.getNotifications(email);
    } catch (e) {
      throw Exception('Failed to load notifications: $e');
    }
  }


  // Update an existing notification
  Future<Notifications> updateNotification(String id, Notifications notification) async {
    try {
      return await _notificationService.updateNotification(id, notification);
    } catch (e) {
      throw Exception('Failed to update notification: $e');
    }
  }

  // Delete a notification
  Future<void> deleteNotification(String id) async {
    try {
      await _notificationService.deleteNotification(id);
    } catch (e) {
      throw Exception('Failed to delete notification: $e');
    }
  }
}
