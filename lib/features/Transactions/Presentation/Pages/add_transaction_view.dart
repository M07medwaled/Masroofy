
import 'package:flutter/material.dart';


import '../../../Category/Data/Models/category_model.dart';

import 'Widgets/amount_input.dart';
import 'Widgets/category_selector.dart';
import 'Widgets/date_selector.dart';
import 'Widgets/transaction_form_button.dart';
import 'Widgets/transaction_type_selector.dart';
import '../../../Category/Presentation/Pages/add_category_view.dart' hide CategoryData;

import '../../../../core/utils/app_messages.dart';
import '../../../Category/Data/Repositories/category_repository.dart';
import '../../Data/Repositories/transaction_repository.dart';

class AddTransactionView extends StatefulWidget {
    final List<CategoryData> categories;
  final VoidCallback onCategoriesChanged;
  final Future<void> Function() onTransactionsChanged;

  const AddTransactionView({
    super.key,
    required this.categories,
    required this.onCategoriesChanged,
    required this.onTransactionsChanged,
  });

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

  String? selectedCategory;
  bool _saving = false;

  DateTime selectedDate = DateTime.now();

  List<CategoryData> get availableCategories {
    return widget.categories
        .where((category) => category.type == selectedType)
        .toList();
  }

  List<String> get categories {
    return availableCategories
        .map((category) => category.name)
        .toList();
  }

  Map<String, Color> get categoryColors {
    return {
      for (var category in availableCategories)
        category.name: category.color,
    };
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
      selectedCategory =
      categories.isNotEmpty ? categories.first : null;
    });
  }

  Future<void> saveTransaction() async {
    if (_saving) return;

    final amountText = amountController.text.trim();

    if (amountText.isEmpty) {
      showAppMessage(context, 'Please enter the amount');
      return;
    }

    final amount = double.tryParse(amountText);
    if (amount == null || !amount.isFinite || amount <= 0) {
      showAppMessage(context, 'Please enter a valid amount');
      return;
    }

    if (selectedCategory == null || !categories.contains(selectedCategory)) {
      showAppMessage(context, 'Please select a category');
      return;
    }

    final category =
        availableCategories.firstWhere((c) => c.name == selectedCategory);

    setState(() => _saving = true);
    try {
      await TransactionRepository().add(
        categoryId: category.id!,
        amount: amount,
        isIncome: selectedType == 'Income',
        description: descriptionController.text.trim(),
        date: selectedDate,
      );
      if (!mounted) return;
      amountController.clear();
      descriptionController.clear();
      selectedDate = DateTime.now();
      showAppMessage(context, 'Transaction saved', isError: false);
      await widget.onTransactionsChanged();
    } catch (e) {
      if (mounted) showAppMessage(context, dbErrorMessage(e));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> openAddCategory() async {
    final newCategory = await Navigator.push<CategoryData>(
      context,
      MaterialPageRoute(
        builder: (context) => AddCategoryView(selectedType: selectedType),
      ),
    );
    if (newCategory == null || !mounted) return;

    final existing = widget.categories
        .where((c) =>
            c.name.toLowerCase() == newCategory.name.toLowerCase() &&
            c.type == newCategory.type)
        .toList();

    CategoryData saved;
    if (existing.isNotEmpty) {
      saved = existing.first;
    } else {
      try {
        saved = await CategoryRepository().add(newCategory);
      } catch (e) {
        if (mounted) showAppMessage(context, dbErrorMessage(e));
        return;
      }
    }
    if (!mounted) return;

    setState(() {
      if (existing.isEmpty) widget.categories.add(saved);
      selectedType = saved.type;
      selectedCategory = saved.name;
    });
    widget.onCategoriesChanged();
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
