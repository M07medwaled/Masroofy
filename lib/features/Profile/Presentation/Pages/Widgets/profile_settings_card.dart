
import 'package:flutter/material.dart';

class ProfileSettingsCard extends StatelessWidget {
  final VoidCallback? onManageCategories;
  final VoidCallback? onMonthlyBudget;

  const ProfileSettingsCard({
    super.key,
    this.onManageCategories,
    this.onMonthlyBudget,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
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
        children: [
          // Manage Categories
          _buildSettingsItem(
            icon: Icons.category_outlined,
            title: 'Manage Categories',
            onTap: onManageCategories,
          ),

          const Divider(
            height: 1,
            thickness: 1,
            color: Color(0xFFEDEEF0),
            indent: 16,
            endIndent: 16,
          ),

          // Monthly Budget
          _buildSettingsItem(
            icon: Icons.account_balance_wallet_outlined,
            title: 'Monthly Budget',
            onTap: onMonthlyBudget,
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsItem({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        child: Row(
          children: [
            // Icon
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: Color(0xFFEDEEF0),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 20,
                color: const Color(0xFF3E4947),
              ),
            ),

            const SizedBox(width: 12),

            // Title
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                  color: Color(0xFF191C1E),
                  fontFamily: 'Inter',
                ),
              ),
            ),

            // Arrow
            const Icon(
              Icons.chevron_right,
              size: 24,
              color: Color(0xFF3E4947),
            ),
          ],
        ),
      ),
    );
  }
}
