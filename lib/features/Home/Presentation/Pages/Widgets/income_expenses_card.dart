
import 'package:flutter/material.dart';

class IncomeExpensesCard extends StatelessWidget {
  final double? totalIncome;
  final double? totalExpenses;

  const IncomeExpensesCard({
    super.key,
    this.totalIncome,
    this.totalExpenses,
  });

  static const Color primaryColor = Color(0xFF0F766E);
  static const Color secondaryColor = Color(0xFF3E4947);
  static const Color expenseColor = Color(0xFFBA1A1A);

  String _formatNumber(double amount) {
    final number = amount.toStringAsFixed(0);

    return number.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => ',',
    );
  }

  Widget _buildAmountCard({
    required String title,
    required double? amount,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 4),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: secondaryColor,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            amount == null
                ? '-- EGP'
                : '${title == 'Income' ? '+' : '-'}${_formatNumber(amount)} EGP',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: amount == null ? secondaryColor : color,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildAmountCard(
            title: 'Income',
            amount: totalIncome,
            color: primaryColor,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildAmountCard(
            title: 'Expenses',
            amount: totalExpenses,
            color: expenseColor,
          ),
        ),
      ],
    );
  }
}
