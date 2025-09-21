import 'package:a6ko/data/services/souhait_service.dart';
import 'package:flutter/material.dart';

import '../data/models/notification.dart';
import '../data/models/panier.dart';
import '../data/models/souhait.dart';
import '../data/repositories/notification_repository.dart';
import '../data/repositories/panier_repository.dart';
import '../data/repositories/souhait_repository.dart';
import '../data/services/notification_service.dart';
import '../data/services/panier_service.dart';


class AppState with ChangeNotifier {
  List<Notifications> notifications = [];

  List<Souhait> souhaitList = [];

  List<Panier> panierList = [];

  // final SouhaitService _souhaitService = SouhaitService();
  final SouhaitRepository _souhaitRepository =SouhaitRepository();

  // final PanierService _panierService = PanierService();
  final PanierRepository _panierRepository = PanierRepository();


  final NotificationService _notificationService = NotificationService();
  final NotificationRepository _notificationRepository = NotificationRepository();
  int unreadCount = 0;

  Future<void> fetchNotifications(String email) async {
    try {
      // notifications = await _notificationService.getNotifications(email);
      notifications = await _notificationRepository.getNotifications(email);

      _updateUnreadCount();  // Update unread count when new notifications are fetched
      notifyListeners();
    } catch (e) {
      print("Failed to fetch notifications: $e");
      throw Exception('$e');
    }
  }

    void _updateUnreadCount() {
    unreadCount = notifications.where((notification) => !notification.lu).length;
  }

  Future<void> markAsRead(String id) async {
    try {
      // Find the notification and update its 'lu' field to true (mark as read)
      final notificationIndex = notifications.indexWhere((notification) => notification.id == id);
      if (notificationIndex != -1) {
        notifications[notificationIndex].lu = true;
        // await _notificationService.updateNotification(id, notifications[notificationIndex]);
        await _notificationRepository.updateNotification(id, notifications[notificationIndex]);
        // After updating the notification, update the unread count
        _updateUnreadCount();
        notifyListeners();  // Notify listeners to update the UI
      }
    } catch (e) {
      print("Failed to mark notification as read: $e");
      throw Exception('$e');
    }
  }

  Future<void> updateNotification(String id, Notifications notification) async {
    try {
      // final updatedNotification = await _notificationService.updateNotification(id, notification);
      final updatedNotification = await _notificationRepository.updateNotification(id, notification);
      final index = notifications.indexWhere((n) => n.id == id);
      if (index != -1) {
        notifications[index] = updatedNotification;
        _updateUnreadCount();
        notifyListeners();
      }
    } catch (e) {
      print("Failed to update notification: $e");
      throw Exception('$e');
    }
  }

  Future<void> deleteNotification(String id) async {
    try {
      // await _notificationService.deleteNotification(id);
      await _notificationRepository.deleteNotification(id);
      notifications.removeWhere((notification) => notification.id == id);
      _updateUnreadCount();
      notifyListeners();
    } catch (e) {
      print("Failed to delete notification: $e");
      throw Exception('$e');
    }
  }

  //souhaits
  Future<void> fetchsouhaitList(String email) async {
    try {
      // souhaitList = await _souhaitService.fetchSouhaitList(email);
      souhaitList = await _souhaitRepository.getSouhaitByEmail(email);

      print("Souhait List length: ${souhaitList.length}");
      notifyListeners();
    } catch (e) {
      print('Error fetching panier list: $e');
      throw Exception('$e');
    }
  }

  Future<void> addToSouhait(Souhait souhait) async {
    try {
      // bool success = await _souhaitService.createSouhait(souhait);
      bool success = await _souhaitRepository.createSouhait(souhait);
      if (success) {
        souhaitList.add(souhait);
        notifyListeners();
      } else {
        print('Article déjà ajouté');
      }
    } catch (e) {
      print('Error adding item to panier: $e');
      throw Exception('$e');
    }
  }

  Future<void> removeFromSouhait(Souhait souhait) async {
    try {
      print("Souhait List before removal: ${souhaitList.length}");
      print("Souhait to remove: $souhait");

      bool isDeleted = await _souhaitRepository.deleteSouhaitByEmail(souhait);

      if (isDeleted) {
        // Print before and after removing to confirm the item is removed
        print("Before removing: $souhaitList");

        souhaitList.removeWhere((s) => s.id == souhait.id);

        // Debugging: Print the list after removal
        print("After removing: $souhaitList");

        notifyListeners();  // Notify listeners to update the UI
        print("Souhait List length after removal: ${souhaitList.length}");
      } else {
        print('Failed to delete the item from repository');
      }
    } catch (e) {
      print('Error removing item from souhait list: $e');
      throw Exception('$e');
    }
  }



  int get souhaitCount => souhaitList.length;

  // Panier
  Future<void> fetchPanierList(String email) async {
    try {
      // panierList = await _panierService.fetchPanierItems({'Email': email});
      panierList = await _panierRepository.getPanierItems(email);
      print("Panier List length: ${panierList.length}");
      notifyListeners();
    } catch (e) {
      print('Error fetching panier list: $e');
      throw Exception('$e');
    }
  }

  Future<void> reloadPanier(String email) async {

    try {
      List<Panier> _panierList = await _panierRepository.getPanierItems(email);
      panierList = _panierList;
      notifyListeners();
    } catch (e) {
      print("Error reloading panier: $e");
    }
  }

  Future<void> addToPanier(Panier panier) async {
    try {
      // bool success = await _panierService.addArticleToPanier(panier);
      bool success = await _panierRepository.addArticleToPanier(panier);
      if (success) {
        panierList.add(panier);
        notifyListeners();
      } else {
        print('Item already exists in the panier');
      }
    } catch (e) {
      print('Error adding item to panier: $e');
      throw Exception('$e');
    }
  }

  Future<void> removeFromPanier(Panier panier) async {
    try {
      bool isDeleted = await _panierRepository.deletePanierItem(panier);

      if (isDeleted) {
        panierList.removeWhere((p) => p.id == panier.id);
        notifyListeners();
      } else {
        print('Failed to delete the item from repository');
      }
    } catch (e) {
      print('Error removing item from panier: $e');
      throw Exception('$e');
    }
  }


  int get panierCount {
    return panierList.length;
  }
}
