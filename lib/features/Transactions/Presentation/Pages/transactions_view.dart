
import 'package:flutter/material.dart';

import '../../../Home/Data/Models/transaction_model.dart';
import 'Widgets/transaction_filter_chips.dart';
import 'Widgets/transaction_list_item.dart';
import 'Widgets/transaction_search_bar.dart';


class TransactionsView extends StatefulWidget {
  final List<TransactionModel>? transactions;

  const TransactionsView({
    super.key,
    this.transactions,
  });

  @override
  State<TransactionsView> createState() => _TransactionsViewState();
}

class _TransactionsViewState extends State<TransactionsView> {
  String searchQuery = '';
  String selectedFilter = 'All';

  static const Color backgroundColor = Color(0xFFF8F9FB);
  static const Color secondaryColor = Color(0xFF3E4947);

  List<TransactionModel> get filteredTransactions {
    final transactions = widget.transactions ?? [];

    return transactions.where((transaction) {
      final query = searchQuery.toLowerCase();

      final matchesSearch =
          (transaction.title ?? '').toLowerCase().contains(query) ||
              (transaction.category ?? '').toLowerCase().contains(query);

      final matchesFilter = selectedFilter == 'All' ||
          (selectedFilter == 'Income' && transaction.isIncome == true) ||
          (selectedFilter == 'Expense' && transaction.isIncome == false);

      return matchesSearch && matchesFilter;
    }).toList();
  }

  String _formatDate(DateTime date) {
    const months = [
      'JAN', 'FEB', 'MAR', 'APR', 'MAY', 'JUN',
      'JUL', 'AUG', 'SEP', 'OCT', 'NOV', 'DEC',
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
}
