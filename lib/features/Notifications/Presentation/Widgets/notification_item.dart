
import 'package:flutter/material.dart';

class NotificationItem extends StatelessWidget {
  final String title;
  final String message;
  final String time;
  final String type;
  final bool isRead;
  final VoidCallback onTap;

  const NotificationItem({
    super.key,
    required this.title,
    required this.message,
    required this.time,
    required this.type,
    required this.isRead,
    required this.onTap,
  });

  // Notification Icon
  IconData get notificationIcon {
    switch (type) {
      case 'warning':
        return Icons.warning_amber_rounded;
      case 'exceeded':
        return Icons.error_outline_rounded;
      case 'reminder':
        return Icons.notifications_active_outlined;
      case 'summary':
        return Icons.bar_chart_rounded;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  // Notification Color
  Color get notificationColor {
    switch (type) {
      case 'warning':
        return const Color(0xFFD97706);
      case 'exceeded':
        return const Color(0xFFDC2626);
      case 'reminder':
        return const Color(0xFF0F766E);
      case 'summary':
        return const Color(0xFF64748B);
      default:
        return const Color(0xFF0F766E);
    }
  }

  // Card Background Color
  Color get cardBackground {
    switch (type) {
      case 'warning':
        return const Color(0xFFFFF7ED);
      case 'exceeded':
        return const Color(0xFFFEF2F2);
      case 'reminder':
        return const Color(0xFFF0FDFA);
      case 'summary':
        return const Color(0xFFF1F5F9);
      default:
        return Colors.white;
    }
  }

  // Card Border Color
  Color get cardBorder {
    switch (type) {
      case 'warning':
        return const Color(0xFFFED7AA);
      case 'exceeded':
        return const Color(0xFFFECACA);
      case 'reminder':
        return const Color(0xFF99F6E4);
      case 'summary':
        return const Color(0xFFCBD5E1);
      default:
        return const Color(0xFFE5E7EB);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(
          color: cardBackground,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: cardBorder,
          ),
        ),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Notification Icon
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.7),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                notificationIcon,
                color: notificationColor,
                size: 23,
              ),
            ),

            const SizedBox(width: 12),

            // Notification Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF263238),
                          ),
                        ),
                      ),

                      // Unread Indicator
                      if (!isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            color: notificationColor,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),

                  const SizedBox(height: 7),

                  Text(
                    message,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: Color(0xFF64748B),
                    ),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    time,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
