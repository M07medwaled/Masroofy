
import 'package:flutter/material.dart';

import '../../../Home/Data/Models/transaction_model.dart';
import '../../../Category/Data/Models/category_model.dart';
import 'Widgets/transaction_filter_chips.dart';
import 'Widgets/transaction_filter_sheet.dart';
import 'Widgets/transaction_list_item.dart';
import 'Widgets/transaction_search_bar.dart';
import 'edit_transaction_view.dart';
import '../../../../core/utils/app_messages.dart';
import '../../Data/Repositories/transaction_repository.dart';

class TransactionsView extends StatefulWidget {
  final List<TransactionModel>? transactions;
  final VoidCallback? onAddTransaction;
  final List<CategoryData> categories;
  final Future<void> Function()? onChanged;

  const TransactionsView({
    super.key,
    this.transactions,
    this.onAddTransaction,
    required this.categories,
    this.onChanged,
  });

  @override
  State<TransactionsView> createState() => _TransactionsViewState();
}

class _TransactionsViewState extends State<TransactionsView> {
  String searchQuery = '';
  String selectedFilter = 'All';

  TransactionFilterOptions? advancedFilters;

  static const Color backgroundColor = Color(0xFFF8F9FB);
  static const Color secondaryColor = Color(0xFF3E4947);

  final _repo = TransactionRepository();

  Future<void> _openEdit(TransactionModel t) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditTransactionView(
          transaction: t,
          categories: widget.categories,
        ),
      ),
    );

    if (!mounted || result == null || t.id == null) return;

    try {
      if (result == 'deleted') {
        await _repo.delete(t.id!);
      } else if (result is TransactionModel) {
        await _repo.update(
          t.id!,
          categoryId: result.categoryId!,
          amount: result.amount!,
          isIncome: result.isIncome!,
          description: result.title ?? '',
          date: result.date!,
        );
      }

      await widget.onChanged?.call();
    } catch (e) {
      if (mounted) showAppMessage(context, dbErrorMessage(e));
    }
  }

  double get transactionsMaxAmount {
    final amounts = (widget.transactions ?? [])
        .map((transaction) => transaction.amount ?? 0)
        .where((amount) => amount > 0)
        .toList();

    if (amounts.isEmpty) return 10000;

    return amounts.reduce((a, b) => a > b ? a : b);
  }

  List<TransactionModel> get filteredTransactions {
    final transactions = widget.transactions ?? [];

    return transactions.where((transaction) {
      final query = searchQuery.toLowerCase();

      // Search Filter
      final matchesSearch =
          (transaction.title ?? '').toLowerCase().contains(query) ||
              (transaction.category ?? '').toLowerCase().contains(query);

      // Transaction Type Filter
      final matchesType = selectedFilter == 'All' ||
          (selectedFilter == 'Income' && transaction.isIncome == true) ||
          (selectedFilter == 'Expense' && transaction.isIncome == false);

      // Category Filter
      final selectedCategories = advancedFilters?.categories ?? [];

      final matchesCategory = selectedCategories.isEmpty ||
          selectedCategories.contains(transaction.category);

      // Amount Filter
      final amount = transaction.amount ?? 0;

      final matchesAmount = advancedFilters == null ||
          (amount >= advancedFilters!.minAmount &&
              amount <= advancedFilters!.maxAmount);

      // Timeframe Filter
      final matchesTimeframe = matchesDate(transaction.date);

      return matchesSearch &&
          matchesType &&
          matchesCategory &&
          matchesAmount &&
          matchesTimeframe;
    }).toList();
  }

  bool matchesDate(DateTime? date) {
    if (advancedFilters == null) return true;
    if (date == null) return false;

    final now = DateTime.now();

    final transactionDate = DateTime(
      date.year,
      date.month,
      date.day,
    );

    if (advancedFilters!.timeframe == 'This Month') {
      return date.year == now.year && date.month == now.month;
    }

    if (advancedFilters!.timeframe == 'Last Month') {
      final lastMonth = DateTime(now.year, now.month - 1);

      return date.year == lastMonth.year &&
          date.month == lastMonth.month;
    }

    if (advancedFilters!.timeframe == 'Custom Range') {
      final range = advancedFilters!.customDateRange;

      if (range == null) return true;

      final startDate = DateTime(
        range.start.year,
        range.start.month,
        range.start.day,
      );

      final endDate = DateTime(
        range.end.year,
        range.end.month,
        range.end.day,
      );

      return !transactionDate.isBefore(startDate) &&
          !transactionDate.isAfter(endDate);
    }

    return true;
  }
  
  // Open Filter Sheet
  void openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return TransactionFilterSheet(
          categories: widget.categories,
          maxAmount: transactionsMaxAmount,
          initial: advancedFilters,
          onChanged: (result) {
            setState(() {
              advancedFilters = result;
              selectedFilter = result.type;
            });
          },
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'JAN',
      'FEB',
      'MAR',
      'APR',
      'MAY',
      'JUN',
      'JUL',
      'AUG',
      'SEP',
      'OCT',
      'NOV',
      'DEC',
    ];

    return '${months[date.month - 1]} ${date.day}';
  }

  String _getDateTitle(DateTime? date) {
    if (date == null) return 'OTHER DATES';

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final transactionDate = DateTime(date.year, date.month, date.day);

    if (transactionDate == today) {
      return 'TODAY · ${_formatDate(date)}';
    }

    if (transactionDate == today.subtract(const Duration(days: 1))) {
      return 'YESTERDAY · ${_formatDate(date)}';
    }

    return _formatDate(date);
  }

  Map<DateTime?, List<TransactionModel>> _groupTransactions(
    List<TransactionModel> transactions,
  ) {
    final groups = <DateTime?, List<TransactionModel>>{};

    for (final transaction in transactions) {
      final date = transaction.date;

      final key = date == null
          ? null
          : DateTime(date.year, date.month, date.day);

      groups.putIfAbsent(key, () => []);
      groups[key]!.add(transaction);
    }

    final sortedKeys = groups.keys.toList()
      ..sort((a, b) {
        if (a == null) return 1;
        if (b == null) return -1;
        return b.compareTo(a);
      });

    return {
      for (final key in sortedKeys) key: groups[key]!,
    };
  }

  @override
  Widget build(BuildContext context) {
    final transactions = filteredTransactions;
    final groups = _groupTransactions(transactions);

    return Container(
      color: backgroundColor,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TransactionSearchBar(
              onChanged: (value) {
                setState(() {
                  searchQuery = value;
                });
              },
              onFilterPressed: openFilterSheet,
            ),

            const SizedBox(height: 12),

            TransactionFilterChips(
              selectedFilter: selectedFilter,
              onSelected: (value) {
                setState(() {
                  selectedFilter = value;
                });
              },
            ),

            const SizedBox(height: 24),

            if (widget.transactions == null)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('Transactions are not available'),
                ),
              )
            else if (widget.transactions!.isEmpty)
              _buildEmptyState()
            else if (transactions.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text('No transactions found'),
                ),
              )
            else
              ...groups.entries.map((entry) {
                final date = entry.key;
                final items = entry.value;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              _getDateTitle(date),
                              style: const TextStyle(
                                color: secondaryColor,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.6,
                              ),
                            ),
                            Text(
                              '${items.length} items',
                              style: const TextStyle(
                                color: secondaryColor,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 8),

                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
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
                            for (int i = 0; i < items.length; i++) ...[
                              TransactionListItem(
                                transaction: items[i],
                                onTap: () => _openEdit(items[i]),
                              ),
                              if (i != items.length - 1)
                                const Divider(
                                  height: 1,
                                  indent: 16,
                                  endIndent: 16,
                                  color: Color(0xFFF2F4F6),
                                ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  // Empty State
  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
          vertical: 40,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: 144,
              height: 144,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x120F766E),
                    blurRadius: 20,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(
                Icons.receipt_long_outlined,
                size: 64,
                color: Color(0xFF0F766E),
              ),
            ),

            const SizedBox(height: 24),

            const Text(
              'No transactions yet',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: Color(0xFF191C1E),
              ),
            ),

            const SizedBox(height: 12),

            const Text(
              'Start tracking your spending by adding your first transaction.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Color(0xFF3E4947),
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: 290,
              height: 52,
              child: ElevatedButton(
                onPressed: widget.onAddTransaction,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: const Text(
                  ' + Add a Transaction',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
