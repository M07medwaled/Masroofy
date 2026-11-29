
import 'package:flutter/material.dart';

import '../../../../Category/Data/Models/category_model.dart';

class TransactionFilterOptions {
  final String type;
  final List<String> categories;
  final String timeframe;
  final DateTimeRange? customDateRange;
  final double minAmount;
  final double maxAmount;

  const TransactionFilterOptions({
    required this.type,
    required this.categories,
    required this.timeframe,
    required this.customDateRange,
    required this.minAmount,
    required this.maxAmount,
  });
}

// Category used inside the filter sheet
class FilterCategory {
  final String name;
  final Color color;

  const FilterCategory({
    required this.name,
    required this.color,
  });
}

class TransactionFilterSheet extends StatefulWidget {
  final List<CategoryData> categories;
  final double maxAmount;
  final ValueChanged<TransactionFilterOptions>? onChanged;

  const TransactionFilterSheet({
    super.key,
    required this.categories,
    required this.maxAmount,
    this.onChanged,
  });

  static const Color primaryColor = Color(0xFF0F766E);
  static const Color selectedColor = Color(0xFFD8E5E2);
  static const Color secondaryColor = Color(0xFF3E4947);

  @override
  State<TransactionFilterSheet> createState() =>
      _TransactionFilterSheetState();
}

class _TransactionFilterSheetState extends State<TransactionFilterSheet> {
  String selectedType = 'All';
  List<String> selectedCategories = [];
  String selectedTimeframe = 'This Month';

  DateTimeRange? customDateRange;

  // Default Categories
  final List<FilterCategory> defaultCategories = const [
    FilterCategory(
      name: 'Salary',
      color: Color(0xFF005C55),
    ),
    FilterCategory(
      name: 'Groceries',
      color: Color(0xFF9C573A),
    ),
    FilterCategory(
      name: 'Coffee & Dining',
      color: Color(0xFF7F4025),
    ),
    FilterCategory(
      name: 'Transport',
      color: Color(0xFF55615F),
    ),
    FilterCategory(
      name: 'Utilities',
      color: Color(0xFFBA1A1A),
    ),
    FilterCategory(
      name: 'Shopping',
      color: Color(0xFF80D5CB),
    ),
    FilterCategory(
      name: 'Freelance',
      color: Color(0xFF9C573A),
    ),
  ];

  // Combine Default Categories and User Categories
  List<FilterCategory> get allCategories {
    final List<FilterCategory> result = [
      ...defaultCategories,
    ];

    for (var category in widget.categories) {
      final alreadyExists = result.any(
            (item) =>
        item.name.toLowerCase() == category.name.toLowerCase(),
      );

      if (!alreadyExists) {
        result.add(
          FilterCategory(
            name: category.name,
            color: category.color,
          ),
        );
      }
    }

    return result;
  }

  void applyFilters() {
    widget.onChanged?.call(
      TransactionFilterOptions(
        type: selectedType,
        categories: List.from(selectedCategories),
        timeframe: selectedTimeframe,
        customDateRange: customDateRange,
        minAmount: 0,
        maxAmount: double.maxFinite,
      ),
    );
  }

  void resetFilters() {
    setState(() {
      selectedType = 'All';
      selectedCategories.clear();
      selectedTimeframe = 'This Month';
      customDateRange = null;
    });

    applyFilters();
  }

  void selectType(String type) {
    setState(() {
      selectedType = type;
    });

    applyFilters();
  }

  void toggleCategory(String category) {
    setState(() {
      if (selectedCategories.contains(category)) {
        selectedCategories.remove(category);
      } else {
        selectedCategories.add(category);
      }
    });

    applyFilters();
  }

  Future<void> selectCustomDateRange() async {
    final now = DateTime.now();

    final result = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(now.year + 5),
      initialDateRange: customDateRange,
    );

    if (result != null && mounted) {
      setState(() {
        customDateRange = result;
        selectedTimeframe = 'Custom Range';
      });

      applyFilters();
    }
  }

  void selectTimeframe(String timeframe) {
    if (timeframe == 'Custom Range') {
      selectCustomDateRange();
      return;
    }

    setState(() {
      selectedTimeframe = timeframe;
      customDateRange = null;
    });

    applyFilters();
  }

  Widget buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: TransactionFilterSheet.secondaryColor,
        ),
      ),
    );
  }

  // Transaction Type Section
  Widget buildTypeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionTitle('Transaction Type'),

        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F4F6),
            borderRadius: BorderRadius.circular(9999),
          ),
          child: Row(
            children: ['All', 'Income', 'Expense'].map((type) {
              final isSelected = selectedType == type;

              return Expanded(
                child: GestureDetector(
                  onTap: () => selectType(type),
                  child: Container(
                    constraints: const BoxConstraints(
                      minHeight: 44,
                    ),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? Colors.white
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(9999),
                      boxShadow: isSelected
                          ? const [
                        BoxShadow(
                          color: Color(0x0C000000),
                          blurRadius: 2,
                          offset: Offset(0, 1),
                        ),
                      ]
                          : [],
                    ),
                    child: Text(
                      type,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: isSelected
                            ? TransactionFilterSheet.primaryColor
                            : TransactionFilterSheet.secondaryColor,
                        fontSize: 14,
                        fontWeight: isSelected
                            ? FontWeight.w600
                            : FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  String formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  String getMonthName(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return months[date.month - 1];
  }

  Widget buildTimeframeOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        constraints: const BoxConstraints(minHeight: 52),
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFD8E5E2)
              : const Color(0xFFF2F4F6),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected
                  ? const Color(0xFF0F766E)
                  : const Color(0xFF3E4947),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                subtitle.isEmpty ? title : '$title ($subtitle)',
                style: TextStyle(
                  color: isSelected
                      ? const Color(0xFF0F766E)
                      : const Color(0xFF191C1E),
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),

            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF0F766E)
                    : const Color(0xFFE1E2E4),
                shape: BoxShape.circle,
              ),
              child: isSelected
                  ? const Icon(
                Icons.check,
                size: 14,
                color: Colors.white,
              )
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget buildTimeframeSection() {
    final now = DateTime.now();
    final lastMonth = DateTime(now.year, now.month - 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildSectionTitle('Timeframe'),

        buildTimeframeOption(
          icon: Icons.calendar_month,
          title: 'This Month',
          subtitle: '${getMonthName(now)} ${now.year}',
          isSelected: selectedTimeframe == 'This Month',
          onTap: () => selectTimeframe('This Month'),
        ),

        const SizedBox(height: 8),

        buildTimeframeOption(
          icon: Icons.calendar_month,
          title: 'Last Month',
          subtitle: '${getMonthName(lastMonth)} ${lastMonth.year}',
          isSelected: selectedTimeframe == 'Last Month',
          onTap: () => selectTimeframe('Last Month'),
        ),

        const SizedBox(height: 8),

        buildTimeframeOption(
          icon: Icons.date_range,
          title: 'Custom Range',
          subtitle: customDateRange == null
              ? ''
              : '${formatDate(customDateRange!.start)} - '
              '${formatDate(customDateRange!.end)}',
          isSelected: selectedTimeframe == 'Custom Range',
          onTap: () => selectTimeframe('Custom Range'),
        ),
      ],
    );
  }

  // Categories Section
  Widget buildCategoriesSection() {
    final categories = allCategories;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Categories',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.24,
                color: TransactionFilterSheet.secondaryColor,
              ),
            ),
            const Text(
              'Multi-select',
              style: TextStyle(
                fontSize: 12,
                color: Color(0xFF55615F),
              ),
            ),
          ],
        ),

        const SizedBox(height: 8),

        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: categories.map((category) {
            final isSelected =
            selectedCategories.contains(category.name);

            return FilterChip(
              label: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: category.color,
                      shape: BoxShape.circle,
                    ),
                  ),

                  const SizedBox(width: 10),

                  Text(category.name),
                ],
              ),
              selected: isSelected,
              onSelected: (_) => toggleCategory(category.name),
              showCheckmark: false,
              backgroundColor: const Color(0xFFF2F4F6),
              selectedColor: TransactionFilterSheet.selectedColor,
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9999),
              ),
              labelStyle: TextStyle(
                color: isSelected
                    ? TransactionFilterSheet.primaryColor
                    : const Color(0xFF191C1E),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
              padding: const EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 8,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(24),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Filter Transactions',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: TransactionFilterSheet.secondaryColor,
                    ),
                  ),

                  TextButton(
                    onPressed: resetFilters,
                    child: const Text(
                      'Reset',
                      style: TextStyle(
                        color: TransactionFilterSheet.primaryColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // Transaction Type
              buildTypeSection(),

              const SizedBox(height: 24),

              // Categories: Default + User Categories
              buildCategoriesSection(),

              const SizedBox(height: 24),

              // Timeframe
              buildTimeframeSection(),
            ],
          ),
        ),
      ),
    );
  }
}
