import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // For formatting the date

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final User? _user = FirebaseAuth.instance.currentUser;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  List<Map<String, dynamic>> _notifications = [];
  bool _isLoading = true;

  // Blue shade colors for different notification types/statuses
  final List<Color> _blueShades = [
    Colors.blue.shade50,
    Colors.blue.shade100,
    Colors.blue.shade200,
    Colors.blue.shade300,
    Colors.blue.shade400,
    Colors.blue.shade500,
    Colors.blue.shade600,
    Colors.blue.shade700,
    Colors.blue.shade800,
    Colors.blue.shade900,
  ];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    if (_user == null) {
      setState(() {
        _isLoading = false;
      });
      return;
    }

    try {
      final querySnapshot = await _firestore
          .collection('notifications')
          .where('userId', isEqualTo: _user!.uid)
          .orderBy('createdAt', descending: true)
          .get();

      final docs = querySnapshot.docs;

      if (docs.isEmpty) {
        // ✅ Explicitly clear notifications if none found
        setState(() {
          _notifications = [];
          _isLoading = false;
        });
        return;
      }

      // Convert to list
      final List<Map<String, dynamic>> loadedNotifications =
      docs.map((doc) {
        final data = doc.data();
        return {
          'id': doc.id,
          'title': data['title'] ?? 'No Title',
          'body': data['body'] ?? '',
          'createdAt': data['createdAt'],
          'isRead': data['isRead'] ?? false,
          'type': data['type'] ?? 'general', // Add type for color variation
        };
      }).toList();

      // Update state before marking as read so UI updates immediately
      setState(() {
        _notifications = loadedNotifications;
        _isLoading = false;
      });

      // Mark notifications as read
      await _markNotificationsAsRead();
    } catch (e) {
      debugPrint('Error loading notifications: $e');
      setState(() {
        _isLoading = false;
        _notifications = [];
      });
    }
  }

  // Mark all unread notifications as read
  Future<void> _markNotificationsAsRead() async {
    final batch = _firestore.batch();

    for (var notification in _notifications) {
      if (notification['isRead'] == false) {
        batch.update(
          _firestore.collection('notifications').doc(notification['id']),
          {'isRead': true},
        );
      }
    }

    await batch.commit();
  }

  // Get blue shade based on notification properties
  Color _getCircleColor(Map<String, dynamic> notification, int index) {
    final bool wasUnread = notification['isRead'] == false;
    final String type = notification['type'] ?? 'general';

    // Different color strategies based on notification properties:

    // Strategy 1: Based on read/unread status
    if (wasUnread) {
      return Colors.blue.shade600; // Bright blue for unread
    } else {
      return Colors.blue.shade300; // Lighter blue for read
    }

    // Strategy 2: Based on notification type (uncomment to use)
    /*
    switch (type) {
      case 'order':
        return Colors.blue.shade700;
      case 'promotion':
        return Colors.blue.shade500;
      case 'system':
        return Colors.blue.shade300;
      default:
        return Colors.blue.shade400;
    }
    */

    // Strategy 3: Cycle through shades based on index (uncomment to use)
    // return _blueShades[index % _blueShades.length];
  }

  // Get icon based on notification type
  IconData _getNotificationIcon(Map<String, dynamic> notification) {
    final String type = notification['type'] ?? 'general';

    switch (type) {
      case 'order':
        return Icons.shopping_bag;
      case 'promotion':
        return Icons.local_offer;
      case 'system':
        return Icons.settings;
      case 'chat':
        return Icons.chat;
      default:
        return Icons.notifications;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        backgroundColor: Colors.blue.shade50, // Light blue app bar
      ),
      body: _user == null
          ? const Center(child: Text('Please log in.'))
          : _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _notifications.isEmpty
          ? const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.notifications_off, size: 64, color: Colors.blueGrey),
            SizedBox(height: 16),
            Text(
              'You have no notifications.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      )
          : ListView.builder(
        itemCount: _notifications.length,
        itemBuilder: (context, index) {
          final data = _notifications[index];
          final timestamp =
          data['createdAt'] as Timestamp?;
          final formattedDate = timestamp != null
              ? DateFormat('MM/dd/yy hh:mm a')
              .format(timestamp.toDate())
              : '';

          final bool wasUnread = data['isRead'] == false;
          final Color circleColor = _getCircleColor(data, index);
          final IconData notificationIcon = _getNotificationIcon(data);

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            elevation: 1,
            child: ListTile(
              leading: Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: circleColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  notificationIcon,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              title: Text(
                data['title'] ?? 'No Title',
                style: TextStyle(
                  fontWeight: wasUnread ? FontWeight.bold : FontWeight.normal,
                  color: wasUnread ? Colors.blue.shade800 : Colors.grey.shade800,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['body'] ?? '',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    formattedDate,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade500,
                    ),
                  ),
                ],
              ),
              isThreeLine: true,
              trailing: wasUnread
                  ? Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.blue.shade600,
                  shape: BoxShape.circle,
                ),
              )
                  : null,
            ),
          );
        },
      ),
    );
  }
}