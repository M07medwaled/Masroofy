
import 'package:flutter/material.dart';

class TransactionFilterChips extends StatelessWidget {
  final String selectedFilter;
  final ValueChanged<String> onSelected;

  const TransactionFilterChips({
    super.key,
    required this.selectedFilter,
    required this.onSelected,
  });

  static const Color primaryColor = Color(0xFF00504A);

  @override
  Widget build(BuildContext context) {
    const filters = ['All', 'Income', 'Expense'];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((filter) {
          final isSelected = selectedFilter == filter;

          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ChoiceChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (_) => onSelected(filter),
              showCheckmark: false,
              backgroundColor: Colors.white,
              selectedColor: const Color(0xFFD8E5E2),
              side: BorderSide.none,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9999),
              ),
              labelStyle: TextStyle(
                color: isSelected
                    ? primaryColor
                    : const Color(0xFF3E4947),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
