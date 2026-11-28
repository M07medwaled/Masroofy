
import 'package:flutter/material.dart';

import '../../../../Core/Widgets/customAppBar.dart';
import '../../../../Core/Widgets/custom_bottom_navigation_bar.dart';

import '../../../Profile/Presentation/Pages/profile_view.dart';
import '../../../Transactions/Presentation/Pages/transactions_view.dart';
import '../../../addTransaction/Presentation/Pages/add_transaction_view.dart';
import '../../Data/Models/transaction_model.dart';
import 'Widgets/balance_card.dart';
import 'Widgets/income_expenses_card.dart';
import 'Widgets/monthly_budget_card.dart';
import 'Widgets/recent_transaction_item.dart';



class HomeView extends StatefulWidget {
  final String? userName;
  final String? currentMonth;

  final double? totalBalance;
  final double? totalIncome;
  final double? totalExpenses;

  final double? monthlyBudget;
  final double? budgetSpent;

  final List<TransactionModel>? recentTransactions;

  final bool isLoading;
  final VoidCallback? onNotificationsTap;

  const HomeView({
    super.key,
    this.userName,
    this.currentMonth,
    this.totalBalance,
    this.totalIncome,
    this.totalExpenses,
    this.monthlyBudget,
    this.budgetSpent,
    this.recentTransactions,
    this.isLoading = false,
    this.onNotificationsTap,
  });

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  int currentIndex = 0;

  static const Color primaryColor = Color(0xFF0F766E);
  static const Color backgroundColor = Color(0xFFF8F9FB);
  static const Color textColor = Color(0xFF191C1E);
  static const Color secondaryColor = Color(0xFF3E4947);

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeContent(),
      TransactionsView(
        transactions: widget.recentTransactions,
      ),
      const AddTransactionView(),
      ProfileView(
        userName: widget.userName ?? 'User',
      ),
    ];

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: CustomAppBar(
        title: currentIndex == 0
            ? 'Home'
            : currentIndex == 1
            ? 'Transactions'
            : currentIndex == 2
            ? 'Add Transaction'
            : 'Profile',
        icon: Icons.notifications_none,
        ontap: widget.onNotificationsTap,
      ),
      body: IndexedStack(
        index: currentIndex,
        children: pages,
      ),
      bottomNavigationBar: CustomBottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
      ),
    );
  }

  // Home Content
  Widget _buildHomeContent() {
    if (widget.isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: primaryColor,
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildWelcomeSection(),

          const SizedBox(height: 24),

          BalanceCard(
            totalBalance: widget.totalBalance,
          ),

          const SizedBox(height: 16),

          IncomeExpensesCard(
            totalIncome: widget.totalIncome,
            totalExpenses: widget.totalExpenses,
          ),

          const SizedBox(height: 24),

          MonthlyBudgetCard(
            monthlyBudget: widget.monthlyBudget,
            budgetSpent: widget.budgetSpent,
          ),

          const SizedBox(height: 24),

          _buildRecentTransactions(),
        ],
      ),
    );
  }

  // Welcome Section
  Widget _buildWelcomeSection() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Hello,',
              style: TextStyle(
                fontSize: 12,
                color: secondaryColor,
              ),
            ),
            Text(
              widget.userName ?? 'User',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 4,
          ),
          decoration: BoxDecoration(
            color: const Color(0x669CF2E8),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            widget.currentMonth ?? '--',
            style: const TextStyle(
              color: primaryColor,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // Recent Transactions
  Widget _buildRecentTransactions() {
    final transactions = widget.recentTransactions;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Transactions',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),

            TextButton(
              onPressed: () {
                setState(() {
                  currentIndex = 1;
                });
              },
              child: const Text(
                'See All',
                style: TextStyle(
                  color: primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (transactions == null)
          const Center(
            child: Text('Transactions are not available'),
          )
        else if (transactions.isEmpty)
          const Center(
            child: Text('No transactions yet'),
          )
        else
          ...transactions.map(
                (transaction) => RecentTransactionItem(
              transaction: transaction,
            ),
          ),
      ],
    );
  }
}
