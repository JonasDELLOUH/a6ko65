// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
//
// class NotificationPService {
//   final FlutterLocalNotificationsPlugin notificationsPlugin =
//   FlutterLocalNotificationsPlugin();
//
//
//
//   Future<void> initNotification() async {
//     // Android initialization settings
//     AndroidInitializationSettings initializationSettingsAndroid =
//     const AndroidInitializationSettings('flutter_logo');
//
//     // iOS initialization settings with notification categories
//     final DarwinInitializationSettings initializationSettingsDarwin =
//     DarwinInitializationSettings(
//       requestAlertPermission: true,
//       requestBadgePermission: true,
//       requestSoundPermission: true,
//       // onDidReceiveLocalNotification:
//       //     (int id, String? title, String? body, String? payload) async {},
//       notificationCategories: [
//         DarwinNotificationCategory(
//           'demoCategory',
//           actions: <DarwinNotificationAction>[
//             DarwinNotificationAction.plain('id_1', 'Action 1'),
//             DarwinNotificationAction.plain(
//               'id_2',
//               'Action 2',
//               options: <DarwinNotificationActionOption>{
//                 DarwinNotificationActionOption.destructive,
//               },
//             ),
//             DarwinNotificationAction.plain(
//               'id_3',
//               'Action 3',
//               options: <DarwinNotificationActionOption>{
//                 DarwinNotificationActionOption.foreground,
//               },
//             ),
//           ],
//           options: <DarwinNotificationCategoryOption>{
//             DarwinNotificationCategoryOption.hiddenPreviewShowTitle,
//           },
//         )
//       ],
//     );
//
//     // Initialize settings for both Android and iOS
//     var initializationSettings = InitializationSettings(
//       android: initializationSettingsAndroid,
//       iOS: initializationSettingsDarwin,
//     );
//
//     // Initialize the notifications plugin
//     await notificationsPlugin.initialize(initializationSettings,
//         onDidReceiveNotificationResponse:
//             (NotificationResponse notificationResponse) async {
//           // Handle notification action responses
//           if (notificationResponse.actionId == 'id_1') {
//             print('Action 1 selected');
//           } else if (notificationResponse.actionId == 'id_2') {
//             print('Action 2 selected');
//           } else if (notificationResponse.actionId == 'id_3') {
//             print('Action 3 selected');
//           }
//         });
//   }
//
//   // Function to return notification details
//   notificationDetails() {
//     return const NotificationDetails(
//       android: AndroidNotificationDetails('channelId', 'channelName',
//           importance: Importance.max),
//       iOS: DarwinNotificationDetails(),
//     );
//   }
//
//   // Function to show notification
//   Future showNotification(
//       {int id = 0, String? title, String? body, String? payLoad}) async {
//     return notificationsPlugin.show(
//         id, title, body, await notificationDetails());
//   }
// }
