
import 'package:flutter/material.dart';

import '../../../Home/Data/Models/transaction_model.dart';
import '../../../Category/Data/Models/category_model.dart';
import '../../../Category/Presentation/Pages/add_category_view.dart'
    hide CategoryData;

import '../../../../core/widgets/delete_confirmation_dialog.dart';

import '../../../../core/utils/app_messages.dart';
import '../../../Category/Data/Repositories/category_repository.dart';

class EditTransactionView extends StatefulWidget {
  final TransactionModel transaction;
  final List<CategoryData> categories;

  const EditTransactionView({
    super.key,
    required this.transaction,
    required this.categories,
  });

  @override
  State<EditTransactionView> createState() =>
      _EditTransactionViewState();
}

class _EditTransactionViewState extends State<EditTransactionView> {
  static const Color primaryColor = Color(0xFF0F766E);
  static const Color backgroundColor = Color(0xFFF8F9FB);
  static const Color secondaryColor = Color(0xFF3E4947);
  static const Color expenseColor = Color(0xFFBA1A1A);

  late TextEditingController amountController;
  late TextEditingController descriptionController;

  late bool isIncome;
  late String selectedCategory;
  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();

    amountController = TextEditingController(
      text: widget.transaction.amount?.toString() ?? '',
    );

    descriptionController = TextEditingController(
      text: widget.transaction.title ?? '',
    );

    isIncome = widget.transaction.isIncome ?? false;
    selectedCategory = widget.transaction.category ?? '';
    selectedDate = widget.transaction.date ?? DateTime.now();

    final categoryExists = widget.categories.any(
          (category) =>
      category.name == selectedCategory &&
          category.type.toLowerCase() ==
              (isIncome ? 'income' : 'expense'),
    );

    if (!categoryExists) {
      selectedCategory = '';
    }
  }

  @override
  void dispose() {
    amountController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  List<CategoryData> get availableCategories {
    return widget.categories
        .where(
          (category) =>
      category.type.toLowerCase() ==
          (isIncome ? 'income' : 'expense'),
    )
        .toList();
  }

  // Open Add Category Page
  Future<void> openAddCategory() async {
    final newCategory = await Navigator.push<CategoryData>(
      context,
      MaterialPageRoute(
        builder: (context) => AddCategoryView(
          selectedType: isIncome ? 'Income' : 'Expense',
        ),
      ),
    );
    if (!mounted || newCategory == null) return;

    final existing = widget.categories
        .where((c) =>
            c.name.toLowerCase() == newCategory.name.toLowerCase() &&
            c.type.toLowerCase() == newCategory.type.toLowerCase())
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
      isIncome = saved.type.toLowerCase() == 'income';
      selectedCategory = saved.name;
    });
  }
  Future<void> selectDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;
      });
    }
  }

  void saveChanges() {
    final amount = double.tryParse(amountController.text);

    if (amount == null || !amount.isFinite || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid amount'),
        ),
      );
      return;
    }

    if (descriptionController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a description'),
        ),
      );
      return;
    }

    final categoryExists = availableCategories.any(
          (category) => category.name == selectedCategory,
    );

    if (!categoryExists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a category'),
        ),
      );
      return;
    }

    final selected =
        availableCategories.firstWhere((c) => c.name == selectedCategory);

    final updatedTransaction = TransactionModel(
      id: widget.transaction.id,
      categoryId: selected.id,
      title: descriptionController.text.trim(),
      category: selectedCategory,
      amount: amount,
      date: selectedDate,
      isIncome: isIncome,
    );
    
    Navigator.pop(context, updatedTransaction);
  }

  // Delete Transaction
  void deleteTransaction() {
    final amount = widget.transaction.amount ?? 0;
    final category = widget.transaction.category ?? 'Other';

    showDialog(
      context: context,
      builder: (dialogContext) {
        return DeleteConfirmationDialog(
          title: 'Delete Transaction?',
          message:
          'Are you sure you want to delete this transaction (${amount.toStringAsFixed(0)} EGP for $category)? This action cannot be undone.',
          confirmText: 'Delete',
          onConfirm: () {
            Navigator.pop(context, 'deleted');
          },
        );
      },
    );
  }

  String formatDate(DateTime date) {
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

    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: backgroundColor.withValues(alpha: 0.9),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Edit Transaction',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Color(0xFF191C1E),
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Transaction Type
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: const Color(0xFFE7E8EA),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Row(
                  children: [
                    _buildTypeButton('Expense', false),
                    _buildTypeButton('Income', true),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Amount Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0C000000),
                      blurRadius: 4,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'TRANSACTION AMOUNT',
                      style: TextStyle(
                        color: secondaryColor,
                        fontSize: 12,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 150,
                          child: TextField(
                            controller: amountController,
                            keyboardType:
                            const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF191C1E),
                            ),
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              hintText: '0',
                            ),
                          ),
                        ),
                        const Text(
                          'EGP',
                          style: TextStyle(
                            fontSize: 20,
                            color: secondaryColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Categories
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Category',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        isIncome ? 'Income' : 'Expense',
                        style: const TextStyle(
                          color: secondaryColor,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 10),
                      InkWell(
                        onTap: openAddCategory,
                        borderRadius: BorderRadius.circular(20),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 5,
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.add_circle_outline,
                                color: primaryColor,
                                size: 18,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Add',
                                style: TextStyle(
                                  color: primaryColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),

              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final category in availableCategories)
                    _buildCategoryChip(category),
                ],
              ),

              const SizedBox(height: 24),

              // Details Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Date',
                      style: TextStyle(
                        color: secondaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: selectDate,
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: backgroundColor,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                          children: [
                            Text(formatDate(selectedDate)),
                            const Icon(
                              Icons.calendar_today,
                              size: 20,
                              color: secondaryColor,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    const Text(
                      'Description',
                      style: TextStyle(
                        color: secondaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: descriptionController,
                      decoration: InputDecoration(
                        hintText: 'Add a note...',
                        filled: true,
                        fillColor: backgroundColor,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: saveChanges,
                  icon: const Icon(Icons.check),
                  label: const Text('Save Changes'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(50),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // Delete Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: TextButton.icon(
                  onPressed: deleteTransaction,
                  icon: const Icon(
                    Icons.delete_outline,
                    color: expenseColor,
                  ),
                  label: const Text(
                    'Delete Transaction',
                    style: TextStyle(color: expenseColor),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTypeButton(String title, bool value) {
    final isSelected = isIncome == value;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            isIncome = value;

            final categories = availableCategories;

            if (!categories.any(
                  (category) => category.name == selectedCategory,
            )) {
              selectedCategory = '';
            }
          });
        },
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(50),
            boxShadow: isSelected
                ? const [
              BoxShadow(
                color: Color(0x12000000),
                blurRadius: 4,
              ),
            ]
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: value ? primaryColor : expenseColor,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  color: isSelected ? primaryColor : secondaryColor,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryChip(CategoryData category) {
    final isSelected = selectedCategory == category.name;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = category.name;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFFD8E5E2)
              : Colors.white,
          borderRadius: BorderRadius.circular(50),
          border: Border.all(
            color: isSelected
                ? primaryColor
                : const Color(0xFFE1E2E4),
          ),
        ),
        child: Row(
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
            const SizedBox(width: 8),
            Text(
              category.name,
              style: TextStyle(
                color: isSelected ? primaryColor : secondaryColor,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
