
import 'package:flutter/material.dart';

import '../../../Category/Presentation/Pages/category_view.dart';
import 'Widgets/initial_balance_card.dart';
import 'Widgets/profile_header.dart';
import 'Widgets/profile_logout_button.dart';
import 'Widgets/profile_settings_card.dart';
import 'Widgets/reminders_card.dart';
import 'monthly_budget_view.dart';



class ProfileView extends StatelessWidget {
  final String userName;
  final String email;
  final String initialBalance;

  const ProfileView({
    super.key,
    required this.userName,
    this.email = '',
    this.initialBalance = '12,000 EGP',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFF8F9FB),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          16,
          16,
          16,
          24,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Header
            ProfileHeader(
              userName: userName,
              email: email,
            ),

            const SizedBox(height: 24),

            // Initial Balance
            InitialBalanceCard(
              balance: initialBalance,
              onEdit: () {
                // TODO: Open edit balance dialog
              },
            ),

            const SizedBox(height: 24),

            // Profile Settings
            ProfileSettingsCard(
              onManageCategories: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const CategoriesView(),
                  ),
                );
              },
              onMonthlyBudget: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MonthlyBudgetView(),
                  ),
                );
              },
            ),

            const SizedBox(height: 24),

            // Reminders
            const RemindersCard(),

            const SizedBox(height: 24),

            // Logout Button
            ProfileLogoutButton(
              onLogout: () {
                // TODO: Implement logout
              },
            ),
          ],
        ),
      ),
    );
  }
}
