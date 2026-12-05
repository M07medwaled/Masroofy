
import 'package:flutter/material.dart';

import '../../../../core/widgets/customAppBar.dart';
import '../Widgets/notification_item.dart';
import '../Widgets/empty_notifications.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/utils/app_messages.dart';

class NotificationsView extends StatefulWidget {
  const NotificationsView({super.key});

  @override
  State<NotificationsView> createState() => _NotificationsViewState();
}

class _NotificationsViewState extends State<NotificationsView> {
  final _db = Supabase.instance.client;
  RealtimeChannel? _channel;

  List<Map<String, dynamic>> notifications = [];
  bool _loading = true;

  static const _types = {
    'budgetWarning': 'warning',
    'budgetExceeded': 'exceeded',
    'dailyReminder': 'reminder',
    'monthlySummary': 'summary',
  };

  @override
  void initState() {
    super.initState();
    _load();
    _listen();
  }

  @override
  void dispose() {
    final c = _channel;
    if (c != null) _db.removeChannel(c);
    super.dispose();
  }

  String _ago(DateTime t) {
    final d = DateTime.now().difference(t);
    if (d.inMinutes < 1) return 'Just now';
    if (d.inMinutes < 60) return '${d.inMinutes}m ago';
    if (d.inHours < 24) return '${d.inHours}h ago';
    if (d.inDays == 1) return 'Yesterday';
    return '${d.inDays}d ago';
  }

  Future<void> _load() async {
    try {
      final rows = await _db
          .from('notifications')
          .select('id, type, title, body, is_read, created_at')
          .order('created_at', ascending: false);
      if (!mounted) return;
      setState(() {
        notifications = rows
            .map<Map<String, dynamic>>((r) => {
                  'id': r['id'],
                  'title': r['title'],
                  'message': r['body'],
                  'time': _ago(DateTime.parse(r['created_at'] as String).toLocal()),
                  'type': _types[r['type']] ?? 'default',
                  'isRead': r['is_read'] as bool,
                })
            .toList();
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showAppMessage(context, dbErrorMessage(e));
    }
  }

  // new notifications show up while the page is open
  void _listen() {
    final uid = _db.auth.currentUser?.id;
    if (uid == null) return;
    _channel = _db
        .channel('notifications_page')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'notifications',
          filter: PostgresChangeFilter(
            type: PostgresChangeFilterType.eq,
            column: 'user_id',
            value: uid,
          ),
          callback: (_) => _load(),
        )
        .subscribe();
  }

  int get unreadCount {
    return notifications.where((item) => item['isRead'] == false).length;
  }

  Future<void> markAsRead(int index) async {
    final n = notifications[index];
    if (n['isRead'] == true) return;
    setState(() => n['isRead'] = true);
    try {
      await _db.from('notifications').update({'is_read': true}).eq('id', n['id']);
    } catch (e) {
      if (!mounted) return;
      setState(() => n['isRead'] = false);
      showAppMessage(context, dbErrorMessage(e));
    }
  }

  Future<void> markAllAsRead() async {
    setState(() {
      for (var notification in notifications) {
        notification['isRead'] = true;
      }
    });
    try {
      await _db
          .from('notifications')
          .update({'is_read': true}).eq('is_read', false);
    } catch (e) {
      if (!mounted) return;
      showAppMessage(context, dbErrorMessage(e));
      _load();
    }
  }

  Future<void> deleteNotification(int index) async {
    final n = notifications[index];
    setState(() => notifications.removeAt(index));
    try {
      await _db.from('notifications').delete().eq('id', n['id']);
    } catch (e) {
      if (!mounted) return;
      showAppMessage(context, dbErrorMessage(e));
      _load();
    }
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
                child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : notifications.isEmpty
                  ? const EmptyNotifications()
                  : ListView.builder(
                itemCount: notifications.length,
                itemBuilder: (context, index) {

                  final notification = notifications[index];

                  return Dismissible(
                        key: ValueKey
                        (notification['id']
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
