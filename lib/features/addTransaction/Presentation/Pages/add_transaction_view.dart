
import 'package:flutter/material.dart';

import 'Widgets/amount_input.dart';
import 'Widgets/category_selector.dart';
import 'Widgets/date_selector.dart';
import 'Widgets/transaction_form_button.dart';
import 'Widgets/transaction_type_selector.dart';
import 'add_category_view.dart';



class AddTransactionView extends StatefulWidget {
  const AddTransactionView({super.key});

  @override
  State<AddTransactionView> createState() =>
      _AddTransactionViewState();
}

class _AddTransactionViewState extends State<AddTransactionView> {
  final TextEditingController amountController =
  TextEditingController();

  final TextEditingController descriptionController =
  TextEditingController();

  String selectedType = 'Income';

  String? selectedCategory = 'Salary';

  DateTime selectedDate = DateTime.now();

  final List<String> incomeCategories = [
    'Salary',
    'Freelance',
    'Investment',
    'Gift',
  ];

  final List<String> expenseCategories = [
    'Groceries',
    'Coffee & Dining',
    'Transport',
    'Utilities',
  ];

  List<String> get categories {
    return selectedType == 'Income'
        ? incomeCategories
        : expenseCategories;
  }

  final Map<String, Color> incomeCategoryColors = {
    'Salary': const Color(0xFF0F766E),
    'Freelance': const Color(0xFF16A34A),
    'Investment': const Color(0xFF0284C7),
    'Gift': const Color(0xFF8B5CF6),
  };

  final Map<String, Color> expenseCategoryColors = {
    'Groceries': const Color(0xFF16A34A),
    'Coffee & Dining': const Color(0xFFD97706),
    'Transport': const Color(0xFF0284C7),
    'Utilities': const Color(0xFF6366F1),
  };

  Map<String, Color> get categoryColors {
    return selectedType == 'Income'
        ? incomeCategoryColors
        : expenseCategoryColors;
  }

  @override
  void dispose() {
    amountController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  void changeTransactionType(String value) {
    setState(() {
      selectedType = value;
      selectedCategory = categories.first;
    });
  }


  void saveTransaction() {
    // Get amount from TextField
    final amountText = amountController.text.trim();

    // Check if amount is empty
    if (amountText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter the amount'),
        ),
      );
      return;
    }

    // Convert amount to double
    final amount = double.tryParse(amountText);

    // Check if amount is valid
    if (amount == null || !amount.isFinite || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid amount'),
        ),
      );
      return;
    }

    // Check category
    if (selectedCategory == null ||
        !categories.contains(selectedCategory)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a category'),
        ),
      );
      return;
    }

    // All validations passed
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Transaction details are valid! Database saving comes next.',
        ),
      ),
    );
  }


  Future<void> openAddCategory() async {
    final newCategory = await Navigator.push<CategoryData>(
      context,
      MaterialPageRoute(
        builder: (context) {
          return AddCategoryView(
            selectedType: selectedType,
          );
        },
      ),
    );

    if (newCategory == null) return;

    setState(() {
      if (newCategory.type == 'Income') {
        if (!incomeCategories.contains(newCategory.name)) {
          incomeCategories.add(newCategory.name);
        }

        incomeCategoryColors[newCategory.name] =
            newCategory.color;
      } else {
        if (!expenseCategories.contains(newCategory.name)) {
          expenseCategories.add(newCategory.name);
        }

        expenseCategoryColors[newCategory.name] =
            newCategory.color;
      }

      selectedType = newCategory.type;
      selectedCategory = newCategory.name;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TransactionTypeSelector(
            selectedType: selectedType,
            onChanged: changeTransactionType,
          ),

          const SizedBox(height: 24),

          AmountInput(
            controller: amountController,
          ),

          const SizedBox(height: 24),

          CategorySelector(
            categories: categories,
            selectedCategory: selectedCategory,
            categoryColors: categoryColors,
            onChanged: (value) {
              setState(() {
                selectedCategory = value;
              });
            },
            onAddCategory: openAddCategory,
          ),

          const SizedBox(height: 24),

          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 4),
            child: Text(
              'Details',
              style: TextStyle(
                color: Color(0xFF3E4947),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 8),

          DateSelector(
            selectedDate: selectedDate,
            onChanged: (value) {
              setState(() {
                selectedDate = value;
              });
            },
          ),

          const SizedBox(height: 8),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
            ),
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
            child: TextField(
              controller: descriptionController,
              decoration: const InputDecoration(
                hintText: 'Add a note...',
                border: InputBorder.none,
              ),
            ),
          ),

          const SizedBox(height: 24),

          TransactionFormButton(
            title: 'Save Transaction',
            onPressed: saveTransaction,
          ),
        ],
      ),
    );
  }
}
