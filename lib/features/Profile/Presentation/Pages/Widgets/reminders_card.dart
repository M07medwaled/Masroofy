
import 'package:flutter/material.dart';
import 'reminder_item.dart';

class RemindersCard extends StatefulWidget {
  const RemindersCard({super.key});

  @override
  State<RemindersCard> createState() => _RemindersCardState();
}

class _RemindersCardState extends State<RemindersCard> {
  bool dailyReminder = true;
  bool budgetAlerts = true;
  bool monthlySummary = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          const Text(
            'REMINDERS',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.60,
              color: Color(0xFF3E4947),
              fontFamily: 'Inter',
            ),
          ),

          const SizedBox(height: 8),

          // Daily Reminder
          ReminderItem(
            title: 'Daily Reminder',
            subtitle: '9:00 PM',
            value: dailyReminder,
            onChanged: (value) {
              setState(() {
                dailyReminder = value;
              });
            },
          ),

          const Divider(
            height: 1,
            color: Color(0xFFEDEEF0),
          ),

          // Budget Alerts
          ReminderItem(
            title: 'Budget Alerts',
            subtitle: 'Notify when nearing 80% of limit',
            value: budgetAlerts,
            onChanged: (value) {
              setState(() {
                budgetAlerts = value;
              });
            },
          ),

          const Divider(
            height: 1,
            color: Color(0xFFEDEEF0),
          ),

          // Monthly Summary
          ReminderItem(
            title: 'Monthly Summary',
            subtitle: 'End-of-month spending digest',
            value: monthlySummary,
            onChanged: (value) {
              setState(() {
                monthlySummary = value;
              });
            },
          ),
        ],
      ),
    );
  }
}
