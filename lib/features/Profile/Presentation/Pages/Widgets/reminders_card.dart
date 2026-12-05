import 'package:flutter/material.dart';
import 'reminder_item.dart';

class RemindersCard extends StatelessWidget {
  final bool dailyReminder;
  final String dailyTime;
  final bool budgetAlerts;
  final bool monthlySummary;
  final VoidCallback onPickTime;
  final ValueChanged<bool> onDailyChanged;
  final ValueChanged<bool> onBudgetChanged;
  final ValueChanged<bool> onSummaryChanged;

  const RemindersCard({
    super.key,
    required this.dailyReminder,
    required this.dailyTime,
    required this.budgetAlerts,
    required this.monthlySummary,
    required this.onPickTime,
    required this.onDailyChanged,
    required this.onBudgetChanged,
    required this.onSummaryChanged,
  });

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

          // Daily Reminder (tap the row to change the time)
          InkWell(
            onTap: onPickTime,
            child: ReminderItem(
              title: 'Daily Reminder',
              subtitle: dailyTime,
              value: dailyReminder,
              onChanged: onDailyChanged,
            ),
          ),

          const Divider(height: 1, color: Color(0xFFEDEEF0)),

          ReminderItem(
            title: 'Budget Alerts',
            subtitle: 'Notify when nearing your budget limit',
            value: budgetAlerts,
            onChanged: onBudgetChanged,
          ),

          const Divider(height: 1, color: Color(0xFFEDEEF0)),

          ReminderItem(
            title: 'Monthly Summary',
            subtitle: 'End-of-month spending digest',
            value: monthlySummary,
            onChanged: onSummaryChanged,
          ),
        ],
      ),
    );
  }
}