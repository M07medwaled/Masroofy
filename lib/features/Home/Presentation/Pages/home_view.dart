
import 'package:flutter/material.dart';

import '../../../../Core/Widgets/customAppBar.dart';
import '../../../../Core/Widgets/custom_bottom_navigation_bar.dart';

import '../../../Notifications/Presentation/Pages/notifications_view.dart';
import '../../../Profile/Presentation/Pages/profile_view.dart';
import '../../../Transactions/Presentation/Pages/transactions_view.dart';
import '../../../Transactions/Presentation/Pages/add_transaction_view.dart';
import '../../../Category/Data/Models/category_model.dart';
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
  final List<CategoryData> categories = [
    // Income Categories
    CategoryData(
      name: 'Salary',
      type: 'Income',
      color: Color(0xFF0F766E),
    ),
    CategoryData(
      name: 'Freelance',
      type: 'Income',
      color: Color(0xFF16A34A),
    ),
    CategoryData(
      name: 'Investment',
      type: 'Income',
      color: Color(0xFF0284C7),
    ),
    CategoryData(
      name: 'Gift',
      type: 'Income',
      color: Color(0xFF8B5CF6),
    ),

    // Expense Categories
    CategoryData(
      name: 'Groceries',
      type: 'Expense',
      color: Color(0xFF16A34A),
    ),
    CategoryData(
      name: 'Coffee & Dining',
      type: 'Expense',
      color: Color(0xFFD97706),
    ),
    CategoryData(
      name: 'Transport',
      type: 'Expense',
      color: Color(0xFF0284C7),
    ),
    CategoryData(
      name: 'Utilities',
      type: 'Expense',
      color: Color(0xFF6366F1),
    ),
  ];
  List<TransactionModel> demoTransactions = [
    TransactionModel(
      title: 'Monthly Salary',
      category: 'Salary',
      amount: 15000,
      date: DateTime.now(),
      isIncome: true,
    ),
    TransactionModel(
      title: 'Grocery Shopping',
      category: 'Groceries',
      amount: 850,
      date: DateTime.now(),
      isIncome: false,
    ),
    TransactionModel(
      title: 'Restaurant Dinner',
      category: 'Food',
      amount: 450,
      date: DateTime.now(),
      isIncome: false,
    ),
    TransactionModel(
      title: 'Freelance Project',
      category: 'Freelance',
      amount: 2500,
      date: DateTime.now().subtract(
        const Duration(days: 1),
      ),
      isIncome: true,
    ),
    TransactionModel(
      title: 'Uber Ride',
      category: 'Transport',
      amount: 120,
      date: DateTime.now().subtract(
        const Duration(days: 1),
      ),
      isIncome: false,
    ),
    TransactionModel(
      title: 'Medical Checkup',
      category: 'Health',
      amount: 700,
      date: DateTime.now().subtract(
        const Duration(days: 2),
      ),
      isIncome: false,
    ),
    TransactionModel(
      title: 'Monthly Salary Bonus',
      category: 'Salary',
      amount: 3000,
      date: DateTime.now().subtract(
        const Duration(days: 3),
      ),
      isIncome: true,
    ),
    TransactionModel(
      title: 'Electricity Bill',
      category: 'Utilities',
      amount: 600,
      date: DateTime.now().subtract(
        const Duration(days: 4),
      ),
      isIncome: false,
    ),
    TransactionModel(
      title: 'Supermarket Shopping',
      category: 'Groceries',
      amount: 1200,
      date: DateTime.now().subtract(
        const Duration(days: 5),
      ),
      isIncome: false,
    ),
    TransactionModel(
      title: 'Taxi Ride',
      category: 'Transport',
      amount: 90,
      date: DateTime.now().subtract(
        const Duration(days: 7),
      ),
      isIncome: false,
    ),
  ];

  static const Color primaryColor = Color(0xFF0F766E);
  static const Color backgroundColor = Color(0xFFF8F9FB);
  static const Color textColor = Color(0xFF191C1E);
  static const Color secondaryColor = Color(0xFF3E4947);

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeContent(),
      TransactionsView(
        // transactions: widget.recentTransactions,
        transactions: demoTransactions,
        // transactions: [],
        // transactions: null,
        onAddTransaction: () {
          setState(() {
            currentIndex = 2;
          });
        },
        // categories: [],
        categories: categories,
      ),
      AddTransactionView(
        categories: categories,
        onCategoriesChanged: () {
          setState(() {});
        },
      ),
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
        ontap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const NotificationsView(),
            ),
          );
        },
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
