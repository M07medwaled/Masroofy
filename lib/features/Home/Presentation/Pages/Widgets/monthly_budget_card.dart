
import 'package:flutter/material.dart';

class MonthlyBudgetCard extends StatelessWidget {
  final double? monthlyBudget;
  final double? budgetSpent;

  const MonthlyBudgetCard({
    super.key,
    this.monthlyBudget,
    this.budgetSpent,
  });

  static const Color primaryColor = Color(0xFF0F766E);
  static const Color textColor = Color(0xFF191C1E);
  static const Color secondaryColor = Color(0xFF3E4947);

  String _formatNumber(double amount) {
    final number = amount.toStringAsFixed(0);

    return number.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => ',',
    );
  }

  String _formatCurrency(double amount) {
    return '${_formatNumber(amount)} EGP';
  }

  @override
  Widget build(BuildContext context) {
    final budget = monthlyBudget;
    final spent = budgetSpent;

    final hasBudget = budget != null && budget > 0 && spent != null;

    final double progress = hasBudget
        ? (spent / budget).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Budget',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Budget Used',
                style: TextStyle(
                  fontSize: 12,
                  color: secondaryColor,
                ),
              ),
              Text(
                hasBudget
                    ? '${(progress * 100).toStringAsFixed(0)}%'
                    : '--',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: primaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: const Color(0xFFE5E9EC),
              valueColor: const AlwaysStoppedAnimation<Color>(
                primaryColor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            hasBudget
                ? '${_formatCurrency(spent)} of ${_formatCurrency(budget)}'
                : '-- EGP',
            style: const TextStyle(
              fontSize: 12,
              color: secondaryColor,
            ),
          ),
        ],
      ),
    );
  }
}
