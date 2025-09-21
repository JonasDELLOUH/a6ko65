// import 'package:flutter/material.dart';
// import '../../data/models/notification.dart';
// import 'package:provider/provider.dart';
//
// import '../../state/app_state.dart';
//
// class NotificationSquare extends StatelessWidget {
//   final Notifications notifications;  // Accept a Notification object
//
//   // Constructor to accept a Notification object
//   const NotificationSquare({super.key, required this.notifications});
//
//   @override
//   Widget build(BuildContext context) {
//     final appState = Provider.of<AppState>(context, listen: false); // Access AppState
//
//     return GestureDetector(
//       onTap: () {
//         // Mark notification as read when tapped
//         if (!notifications.lu) {
//           appState.markAsRead(notifications.id);  // Update notification status
//         }
//       },
//       child: Container(
//         height: 140,
//         child: Padding(
//           padding: const EdgeInsets.symmetric(horizontal: 20),
//           child: Column(
//             children: [
//               // Title and Profile Image
//               Container(
//                 height: 35,
//                 child: Row(
//                   children: [
//                     // Profile image with default placeholder
//                     Container(
//                       height: 25,
//                       width: 25,
//                       decoration: BoxDecoration(
//                         color: Colors.grey,
//                         shape: BoxShape.circle,
//                         border: Border.symmetric(
//                           horizontal: BorderSide(color: Colors.black),
//                           vertical: BorderSide(color: Colors.black),
//                         ),
//                       ),
//                       child: Icon(Icons.person, size: 18, color: Colors.white),  // Placeholder icon
//                     ),
//                     SizedBox(width: 5),
//                     // Notification title (using the "name" from the Notification object)
//                     Text(
//                       notifications.name,
//                       style: TextStyle(
//                         fontWeight: FontWeight.bold,
//                         fontSize: 12,
//                         color: notifications.lu ? Colors.black : Colors.white, // Text color changes when the notification is read/unread
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               SizedBox(height: 3),
//
//               // Notification message (using the "message" from the Notification object)
//               Expanded(
//                 child: Container(
//                   child: RichText(
//                     text: TextSpan(
//                       style: TextStyle(
//                         color: Colors.black87, // Text color based on read status
//                         fontWeight: notifications.lu ? FontWeight.w300 : FontWeight.w500,
//                       ),
//                       text: notifications.message,
//                     ),
//                   ),
//                 ),
//               ),
//               SizedBox(height: 3),
//
//               // Time ago (using the "dte" from the Notification object)
//               Container(
//                 alignment: AlignmentDirectional.centerEnd,
//                 height: 25,
//                 child: Text(
//                   _formatTimeAgo(notifications.dte.type),
//                   style: TextStyle(color: Colors.black87, fontSize: 12, fontWeight: notifications.lu ? FontWeight.w200: FontWeight.w400),
//                 ),
//               ),
//               SizedBox(height: 10),
//
//               // Divider line
//               Divider(
//                 height: 1,
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   // Helper function to format the time (you can expand this with real time formatting logic)
//   String _formatTimeAgo(DateTime dte) {
//     final Duration difference = DateTime.now().difference(dte);
//
//     // For months and years, we need to consider months in the difference.
//     if (difference.inDays >= 365) {
//       final years = (difference.inDays / 365).floor();
//       return '$years an${years > 1 ? 's' : ''}';
//     } else if (difference.inDays >= 30) {
//       final months = (difference.inDays / 30).floor();
//       return '$months mois${months > 1 ? 's' : ''}';
//     } else if (difference.inDays > 0) {
//       return '${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}';
//     } else if (difference.inHours > 0) {
//       return '${difference.inHours} heure${difference.inHours > 1 ? 's' : ''}';
//     } else if (difference.inMinutes > 0) {
//       return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''}';
//     } else {
//       return "moins d'une minute";
//     }
//   }
// }

import 'package:flutter/material.dart';
import '../../data/models/notification.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';

class NotificationSquare extends StatelessWidget {
  final Notifications notifications;  // Accept a Notification object

  const NotificationSquare({super.key, required this.notifications});

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false); // Access AppState

    return Container(
      height: 140,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            // Title and Profile Image
            Container(
              height: 35,
              child: Row(
                children: [
                  // Profile image with default placeholder
                  Container(
                    height: 25,
                    width: 25,
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      shape: BoxShape.circle,
                      border: Border.symmetric(
                        horizontal: BorderSide(color: Colors.black),
                        vertical: BorderSide(color: Colors.black),
                      ),
                    ),
                    child: Icon(Icons.person, size: 18, color: Colors.white),  // Placeholder icon
                  ),
                  SizedBox(width: 5),
                  // Notification title (using the "name" from the Notification object)
                  Text(
                    notifications.name,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                      color: notifications.lu ? Colors.black : Colors.white, // Text color changes when the notification is read/unread
                    ),
                  ),
                  Spacer(),
                  // Show a "Mark as Read" icon only if the notification is unread
                  if (!notifications.lu)
                    IconButton(
                      icon: Icon(Icons.check_circle_outline, color: Color(0xff5ca786)),
                      onPressed: () {
                        appState.markAsRead(notifications.id);  // Mark as read when clicked
                      },
                    ),
                ],
              ),
            ),
            SizedBox(height: 3),

            // Notification message (using the "message" from the Notification object)
            Expanded(
              child: Container(
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(
                      color: Colors.black87, // Text color based on read status
                      fontWeight: notifications.lu ? FontWeight.w300 : FontWeight.w500,
                    ),
                    text: notifications.message,
                  ),
                ),
              ),
            ),
            SizedBox(height: 3),

            // Time ago (using the "dte" from the Notification object)
            Container(
              alignment: AlignmentDirectional.centerEnd,
              height: 25,
              child: Text(
                _formatTimeAgo(notifications.dte.type),
                style: TextStyle(color: Colors.black87, fontSize: 12, fontWeight: notifications.lu ? FontWeight.w200: FontWeight.w400),
              ),
            ),
            SizedBox(height: 10),

            // Divider line
            Divider(
              height: 1,
            ),
          ],
        ),
      ),
    );
  }

  // Helper function to format the time (you can expand this with real time formatting logic)
  String _formatTimeAgo(DateTime dte) {
    final Duration difference = DateTime.now().difference(dte);

    if (difference.inDays >= 365) {
      final years = (difference.inDays / 365).floor();
      return '$years an${years > 1 ? 's' : ''}';
    } else if (difference.inDays >= 30) {
      final months = (difference.inDays / 30).floor();
      return '$months mois${months > 1 ? 's' : ''}';
    } else if (difference.inDays > 0) {
      return '${difference.inDays} jour${difference.inDays > 1 ? 's' : ''}';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} heure${difference.inHours > 1 ? 's' : ''}';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute${difference.inMinutes > 1 ? 's' : ''}';
    } else {
      return "moins d'une minute";
    }
  }
}
