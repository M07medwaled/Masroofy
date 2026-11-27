
import 'package:flutter/material.dart';

class BalanceCard extends StatelessWidget {
  final double? totalBalance;

  const BalanceCard({
    super.key,
    this.totalBalance,
  });

  static const Color secondaryColor = Color(0xFF3E4947);
  static const Color textColor = Color(0xFF191C1E);

  String _formatNumber(double amount) {
    final number = amount.toStringAsFixed(0);

    return number.replaceAllMapped(
      RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => ',',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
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
            'Total Balance',
            style: TextStyle(
              fontSize: 12,
              color: secondaryColor,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            totalBalance == null
                ? '-- EGP'
                : '${_formatNumber(totalBalance!)} EGP',
            style: const TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w700,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
