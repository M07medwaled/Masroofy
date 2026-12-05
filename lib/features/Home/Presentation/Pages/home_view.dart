
import 'package:flutter/material.dart';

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
import '../../../../core/utils/app_messages.dart';
import '../../../Category/Data/Repositories/category_repository.dart';
import '../../../Transactions/Data/Repositories/transaction_repository.dart';

import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../Profile/Presentation/Pages/monthly_budget_view.dart';
import '../../../../core/widgets/customAppBar.dart';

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

  final _categoryRepo = CategoryRepository();
  final _txnRepo = TransactionRepository();

  List<CategoryData> categories = [];
  List<TransactionModel> transactions = [];

  String? _userName;
  String? _currentMonth;
  double? _totalBalance;
  double? _totalIncome;
  double? _totalExpenses;
  double? _monthlyBudget;
  double? _budgetSpent;
  bool _loading = true;

  int _unread = 0;
  bool _notifInit = false;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    final db = Supabase.instance.client;
    final now = DateTime.now();
    final monthStart =
        DateTime(now.year, now.month, 1).toIso8601String().substring(0, 10);

    try {
      final cats = await _categoryRepo.getAll();
      final txns = await _txnRepo.getAll();
      final profile = await db.from('profiles').select('name').single();
      final dash =
          await db.rpc('get_dashboard', params: {'p_month': monthStart});
      final budget = await db
          .from('budgets')
          .select('amount')
          .eq('month_key', monthStart)
          .maybeSingle();
      final unreadRows = await db
          .from('notifications')
          .select('title, body')
          .eq('is_read', false)
          .order('created_at', ascending: false);

      final rows = dash as List;
      final row =
          rows.isNotEmpty ? rows.first as Map<String, dynamic> : null;
      final income = (row?['month_income'] as num?)?.toDouble() ?? 0;
      final expense = (row?['month_expense'] as num?)?.toDouble() ?? 0;
      final prevUnread = _unread;

      if (!mounted) return;

      setState(() {
        categories = cats;
        transactions = txns;
        _userName = profile['name'] as String?;
        _currentMonth = DateFormat('MMMM yyyy').format(now);
        _totalBalance = (row?['total_balance'] as num?)?.toDouble() ?? 0;
        _totalIncome = income;
        _totalExpenses = expense;
        _monthlyBudget = (budget?['amount'] as num?)?.toDouble();
        _budgetSpent = expense;
        _unread = unreadRows.length;
        _loading = false;
      });

      // a new notification arrived since the last load
      if (_notifInit && unreadRows.length > prevUnread) {
        final n = unreadRows.first;
        showAppMessage(context, '${n['title']}: ${n['body']}', isError: false);
      }

      _notifInit = true;
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showAppMessage(context, dbErrorMessage(e));
    }
  }

  static const Color primaryColor = Color(0xFF0F766E);
  static const Color backgroundColor = Color(0xFFF8F9FB);
  static const Color textColor = Color(0xFF191C1E);
  static const Color secondaryColor = Color(0xFF3E4947);

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildHomeContent(),
      TransactionsView(
        transactions: transactions,
        onAddTransaction: () {
          setState(() {
            currentIndex = 2;
          });
        },
        categories: categories,
        onChanged: loadData,
      ),
      AddTransactionView(
        categories: categories,
        onCategoriesChanged: () {
          setState(() {});
        },
        onTransactionsChanged: () async {
          await loadData();
          if (mounted) setState(() => currentIndex = 1);
        },
      ),
            ProfileView(
        userName: _userName ?? 'User',
        onChanged: loadData,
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
        showDot: _unread > 0,
        ontap: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const NotificationsView(),
            ),
          );
          loadData();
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

          if (index == 0) {
            loadData();
          }
        },
      ),
    );
  }
  // Home Content
  Widget _buildHomeContent() {
    if (_loading) {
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
            totalBalance: _totalBalance,
          ),

          const SizedBox(height: 16),

          IncomeExpensesCard(
            totalIncome: _totalIncome,
            totalExpenses: _totalExpenses,
          ),

          const SizedBox(height: 24),

          if (_monthlyBudget != null && _monthlyBudget! > 0) ...[
            GestureDetector(
              onTap: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MonthlyBudgetView(),
                  ),
                );

                await loadData();
              },
              child: MonthlyBudgetCard(
                monthlyBudget: _monthlyBudget,
                budgetSpent: _budgetSpent,
              ),
            ),
            const SizedBox(height: 24),
          ],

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
              _userName ?? 'User',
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
            _currentMonth ?? '--',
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
    final transactions = this.transactions.take(5).toList();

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

        if (transactions.isEmpty)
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
