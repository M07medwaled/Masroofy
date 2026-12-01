
import 'package:flutter/material.dart';

import '../../../../core/widgets/customAppBar.dart';
import '../Widgets/notification_item.dart';
import '../Widgets/empty_notifications.dart';

class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key});

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {

  List<Map<String, dynamic>> notifications = [
    {
      'title': 'Budget Warning',
      'message':
      'You have used 80% of your Dining Out budget (2,400 / 3,000 EGP).',
      'time': '12m ago',
      'type': 'warning',
      'isRead': false,
    },
    {
      'title': 'Budget Exceeded',
      'message':
      'Your Shopping budget has been exceeded by 450 EGP (2,450 / 2,000 EGP).',
      'time': '2h ago',
      'type': 'exceeded',
      'isRead': false,
    },
    {
      'title': 'Daily Reminder',
      'message':
      "Don't forget to log today's cash & card expenses. You spent 1,850 EGP today.",
      'time': 'Yesterday',
      'type': 'reminder',
      'isRead': false,
    },
    {
      'title': 'Monthly Summary',
      'message':
      'Your May report is ready. You spent 14,200 EGP and saved 3,800 EGP.',
      'time': '3d ago',
      'type': 'summary',
      'isRead': false,
    },
  ];

  int get unreadCount {
    return notifications.where((item) => item['isRead'] == false).length;
  }

  void markAsRead(int index) {
    setState(() {
      notifications[index]['isRead'] = true;
    });
  }

  void markAllAsRead() {
    setState(() {
      for (var notification in notifications) {
        notification['isRead'] = true;
      }
    });
  }

  void deleteNotification(int index) {
    setState(() {
      notifications.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),

      appBar: CustomAppBar(
        title: 'Notifications',
        icon: Icons.arrow_back_ios,
        ontap: () {
          Navigator.pop(context);
        },
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          children: [

            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE6F4F1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$unreadCount unread',
                    style: const TextStyle(
                      color: Color(0xFF0F766E),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const Spacer(),

                if (notifications.isNotEmpty && unreadCount > 0)
                  TextButton(
                    onPressed: markAllAsRead,
                    child: const Text(
                      'Mark all as read',
                      style: TextStyle(
                        color: Color(0xFF0F766E),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 15),

            // Notifications List or Empty State
            Expanded(
              child: notifications.isEmpty
                  ? const EmptyNotifications()
                  : ListView.builder(
                itemCount: notifications.length,
                itemBuilder: (context, index) {

                  final notification = notifications[index];

                  return Dismissible(
                    key: ValueKey(
                      '${notification['title']}_$index',
                    ),
                    direction: DismissDirection.endToStart,

                    onDismissed: (direction) {
                      deleteNotification(index);
                    },

                    background: Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.only(right: 20),
                      alignment: Alignment.centerRight,
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.delete_outline,
                        color: Colors.white,
                        size: 25,
                      ),
                    ),

                    child: NotificationItem(
                      title: notification['title'],
                      message: notification['message'],
                      time: notification['time'],
                      type: notification['type'],
                      isRead: notification['isRead'],
                      onTap: () {
                        markAsRead(index);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
