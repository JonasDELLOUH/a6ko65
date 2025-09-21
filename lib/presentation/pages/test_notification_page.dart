// import 'package:flutter/material.dart';
//
// import '../../data/services/notificationp_service.dart';
//
// class TestNotificationPage extends StatelessWidget {
//   final NotificationPService notificationService = NotificationPService();
//
//   TestNotificationPage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text('Test Notification')),
//       body: Center(
//         child: ElevatedButton(
//           onPressed: () async {
//             // Show the test notification when the button is pressed
//             await notificationService.showNotification();
//           },
//           child: Text('Show Test Notification'),
//         ),
//       ),
//     );
//   }
// }

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';

import '../../data/services/notification_service.dart';


// class NotificationScreen extends StatefulWidget {
//   @override
//   _NotificationScreenState createState() => _NotificationScreenState();
// }
//
// class _NotificationScreenState extends State<NotificationScreen> {
//   FirebaseMessaging messaging = FirebaseMessaging.instance;
//
//   @override
//   void initState() {
//     super.initState();
//
//     // Request permissions (iOS)
//     messaging.requestPermission(
//       alert: true,
//       badge: true,
//       sound: true,
//     );
//
//     // Get token
//     messaging.getToken().then((token) {
//       print("Firebase Messaging Token: $token");
//     });
//
//     // Handle foreground messages
//     FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//       print('Message received in foreground: ${message.notification?.title}');
//       // Handle the message as needed
//     });
//
//     // Handle background messages
//     FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
//   }
//
//   // Background message handler (must be a top-level function)
//   static Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//     print('Background message: ${message.notification?.title}');
//     // You can process the notification here
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text("FCM Push Notifications")),
//       body: Center(child: Text("Wait for notifications")),
//     );
//   }
// }

class NotificationScreen extends StatefulWidget {
  @override
  _NotificationScreenState createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  final NotificationService _notificationService = NotificationService();
  String? _deviceToken;

  @override
  void initState() {
    super.initState();
    // Request permissions for notifications on iOS
    FirebaseMessaging.instance.requestPermission();

    // Get the FCM device token when the app starts
    _getFCMToken();

    // Handling foreground notifications
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print('Message received in foreground: ${message.notification?.title}');
      // Handle the message as needed
      _showNotificationDialog(message);
    });

    // Handling background notifications
    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);

    // Handle when the app is opened from a notification
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      print('App opened from notification: ${message.notification?.title}');
    });
  }

  // Get the FCM device token
  Future<void> _getFCMToken() async {
    FirebaseMessaging messaging = FirebaseMessaging.instance;

    // Get the FCM device token
    String? token = await messaging.getToken();

    setState(() {
      _deviceToken = token;
    });

    if (token != null) {
      print("FCM Device Token: $token");
    } else {
      print("Failed to get FCM token");
    }
  }

  // Show a dialog when a foreground notification is received
  void _showNotificationDialog(RemoteMessage message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(message.notification?.title ?? 'No Title'),
          content: Text(message.notification?.body ?? 'No Body'),
          actions: <Widget>[
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text('OK'),
            ),
          ],
        );
      },
    );
  }

  // Background message handler (must be a top-level function)
  static Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
    print('Background message: ${message.notification?.title}');
    // You can process the notification in the background here
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('FCM Push Notification Test'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Display the device token (for testing)
            _deviceToken != null
                ? Text("FCM Token: $_deviceToken")
                : CircularProgressIndicator(),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                if (_deviceToken != null) {
                  String title = 'Test Title';
                  String body = 'This is a test notification';
                  _notificationService.sendPushNotification(
                    _deviceToken!,
                    title,
                    body,
                  );
                } else {
                  print("Device token is not available yet.");
                }
              },
              child: Text('Send Test Notification'),
            ),
          ],
        ),
      ),
    );
  }
}
