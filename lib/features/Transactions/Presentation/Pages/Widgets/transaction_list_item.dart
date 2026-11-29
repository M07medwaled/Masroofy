
import 'package:flutter/material.dart';
import '../../../../Home/Data/Models/transaction_model.dart';

class TransactionListItem extends StatelessWidget {
  final TransactionModel transaction;
  final VoidCallback? onTap;

  const TransactionListItem({
    super.key,
    required this.transaction,
    this.onTap,
  });

  static const Color primaryColor = Color(0xFF0F766E);
  static const Color expenseColor = Color(0xFFBA1A1A);
  static const Color textColor = Color(0xFF191C1E);
  static const Color secondaryColor = Color(0xFF3E4947);

  String _formatNumber(double amount) {
    return amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => ',',
    );
  }

  Color _getCategoryColor() {
    if (transaction.isIncome == true) {
      return primaryColor;
    }

    switch (transaction.category?.toLowerCase()) {
      case 'groceries':
        return const Color(0xFF7F4025);
      case 'food':
        return const Color(0xFF9C573A);
      case 'transport':
        return const Color(0xFF55615F);
      case 'health':
        return expenseColor;
      default:
        return secondaryColor;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isIncome = transaction.isIncome;
    final amount = transaction.amount;

    final amountColor = isIncome == null
        ? secondaryColor
        : isIncome
        ? primaryColor
        : expenseColor;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    transaction.title ?? 'Transaction',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _getCategoryColor(),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          transaction.category ?? 'Other',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: secondaryColor,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              amount == null
                  ? '-- EGP'
                  : '${isIncome == null ? '' : isIncome ? '+' : '-'}EGP ${_formatNumber(amount)}',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: amountColor,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
