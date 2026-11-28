
import 'package:flutter/material.dart';

class InitialBalanceCard extends StatelessWidget {
  final String balance;
  final VoidCallback? onEdit;

  const InitialBalanceCard({
    super.key,
    required this.balance,
    this.onEdit,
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
      child: Row(
        children: [
          // Wallet Icon
          Container(
            width: 40,
            height: 40,
            decoration: const BoxDecoration(
              color: Color(0xFFD8E5E2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.account_balance_wallet_outlined,
              color: Color(0xFF0F766E),
              size: 22,
            ),
          ),

          const SizedBox(width: 8),

          // Balance Information
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'INITIAL BALANCE',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.24,
                    color: Color(0xFF3E4947),
                    fontFamily: 'Inter',
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  balance,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF191C1E),
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Edit Button
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: onEdit,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF2F4F6),
                foregroundColor: const Color(0xFF005C55),
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                shape: const StadiumBorder(),
              ),
              child: const Text(
                'Edit',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
