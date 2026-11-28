
import 'package:flutter/material.dart';
import '../../../Data/Models/transaction_model.dart';

class RecentTransactionItem extends StatelessWidget {
  final TransactionModel transaction;

  const RecentTransactionItem({
    super.key,
    required this.transaction,
  });

  static const Color primaryColor = Color(0xFF0F766E);
  static const Color secondaryColor = Color(0xFF3E4947);
  static const Color textColor = Color(0xFF191C1E);
  static const Color expenseColor = Color(0xFFBA1A1A);

  IconData _getCategoryIcon(String? category) {
    switch (category?.toLowerCase()) {
      case 'food':
        return Icons.restaurant_outlined;
      case 'transport':
        return Icons.directions_car_outlined;
      case 'shopping':
        return Icons.shopping_bag_outlined;
      case 'salary':
        return Icons.account_balance_wallet_outlined;
      case 'bills':
        return Icons.receipt_long_outlined;
      default:
        return Icons.category_outlined;
    }
  }

  String _formatNumber(double amount) {
    final number = amount.toStringAsFixed(0);

    return number.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => ',',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.isIncome;

    final color = isIncome == null
        ? secondaryColor
        : isIncome
        ? primaryColor
        : expenseColor;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 12,
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFFF2F4F6),
            child: Icon(
              _getCategoryIcon(transaction.category),
              color: secondaryColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title ?? 'Transaction',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    color: textColor,
                  ),
                ),
                Text(
                  transaction.category ?? 'Other',
                  style: const TextStyle(
                    fontSize: 12,
                    color: secondaryColor,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            transaction.amount == null
                ? '-- EGP'
                : '${isIncome == null ? '' : isIncome ? '+' : '-'}${_formatNumber(transaction.amount!)} EGP',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
