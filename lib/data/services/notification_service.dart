import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../core/constants.dart';
import '../models/notification.dart';

class NotificationService {
  final String _baseUrl = Constants.baseUrl;
  static const String _serverKey = '562458369881';
  static const String _fcmUrl = 'https://fcm.googleapis.com/fcm/send';

  // Fetch a list of notifications
  Future<List<Notifications>> getNotifications(String email) async {
    try {
      final url = Uri.parse('$_baseUrl/api/notification/filtre');
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode({'email': email}),  // Pass any filters if provided
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        final List<dynamic> notificationListJson = responseData['data'];
        List<Notifications> notifications = [];
        for (var item in notificationListJson) {
          try {
            final notification = Notifications.fromJson(item);
            if (notification != null) {
              notifications.add(notification);
            } else {
              print('Skipping invalid notifications.');
            }
          } catch (e) {
            print('Error parsing notifications: $e');
          }
        }
        return notifications;
      } else {
        throw Exception('Failed to load notifications: ${response.body}');
      }
    } catch (e) {
      print('Error fetching notifications: $e');
      throw Exception('Error fetching notifications: $e');
    }
  }

  // Update an existing notification
  Future<Notifications> updateNotification(String id, Notifications notification) async {
    try {
      final url = Uri.parse('$_baseUrl/api/notification/update/$id');
      final response = await http.put(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: json.encode(notification.toJson()),
      );

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);
        return Notifications.fromJson(responseData['data']);
      } else {
        throw Exception('Failed to update notification: ${response.body}');
      }
    } catch (e) {
      print('Error updating notification: $e');
      throw Exception('Error updating notification: $e');
    }
  }

  // Delete a notification
  Future<void> deleteNotification(String id) async {
    try {
      final url = Uri.parse('$_baseUrl/api/notification/delete/$id');
      final response = await http.delete(
        url,
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
        },
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete notification: ${response.body}');
      }
    } catch (e) {
      print('Error deleting notification: $e');
      throw Exception('Error deleting notification: $e');
    }
  }

  // Future<void> sendPushNotification(String deviceToken, String title, String body) async {
  //   try {
  //     final response = await http.post(
  //       Uri.parse(_fcmUrl),
  //       headers: <String, String>{
  //         'Authorization': 'key=$_serverKey',
  //         'Content-Type': 'application/json',
  //       },
  //       body: json.encode({
  //         'to': deviceToken,
  //         'notification': {
  //           'title': title,
  //           'body': body,
  //         },
  //       }),
  //     );
  //
  //     if (response.statusCode == 200) {
  //       print("Notification sent successfully!");
  //     } else {
  //       print("Failed to send notification: ${response.statusCode}");
  //       print("Response body: ${response.body}");
  //     }
  //   } catch (e) {
  //     print("Error sending notification: $e");
  //   }
  // }

  Future<void> sendPushNotification(String token, String title, String body) async {
    final Uri url = Uri.parse('https://fcm.googleapis.com/fcm/send');
    final headers = {
      'Authorization': 'key=$_serverKey', // Ensure this is the correct server key
      'Content-Type': 'application/json',
    };

    // Declare the body variable first and then assign it
    final bodyData = json.encode({
      'to': token,
      'notification': {
        'title': title,
        'body': body,
      },
    });

    try {
      final response = await http.post(url, headers: headers, body: bodyData);

      if (response.statusCode == 200) {
        print('Notification sent successfully!');
      } else {
        print('Failed to send notification: ${response.statusCode}');
        print('Response body: ${response.body}');
      }
    } catch (e) {
      print('Error sending notification: $e');
    }
  }
}
