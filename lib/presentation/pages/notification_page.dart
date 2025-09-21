import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../state/app_state.dart';
import '../utils/articlestext_styles.dart';
import '../widgets_components/notification_square.dart';

class NotificationPage extends StatefulWidget {
  final String userEmail;

  const NotificationPage({super.key, required this.userEmail});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  bool _isLoading = true;

  // Load notifications from AppState
  void _loadNotifications() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Fetch notifications via AppState
      await Provider.of<AppState>(context, listen: false).fetchNotifications(widget.userEmail);
    } catch (e) {
      print('Error loading notifications: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadNotifications();  // Load notifications when the page is initialized
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);
    final notifications = appState.notifications;
    final unreadCount = notifications.where((notification) => !notification.lu).length;

    return Scaffold(
      appBar: AppBar(
        actions: [
          SizedBox(width: 55),
        ],
        title: Center(
          child: Text(
            "NOTIFICATIONS (${unreadCount > 0 ? unreadCount : '0'})",
            style: ArticlestextStyles.titre,
          ),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: Color(0xff5ca786)))
          : notifications.isEmpty
          ? Center(child: Text('Aucune notification trouvée'))
          : ListView.builder(
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notification = notifications[index];

          // Display notifications without onTap functionality
          return NotificationSquare(notifications: notification);
        },
      ),
    );
  }
}
