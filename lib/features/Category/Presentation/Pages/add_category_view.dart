
import 'package:flutter/material.dart';

import '../../../Transactions/Presentation/Pages/Widgets/transaction_type_selector.dart';
import '../../Data/Models/category_model.dart';

// // البيانات التي سترجع إلى صفحة Add Transaction
// class CategoryData {
//   final String name;
//   final String type;
//   final Color color;

//   CategoryData({
//     required this.name,
//     required this.type,
//     required this.color,
//   });
// }

class AddCategoryView extends StatefulWidget {
  final String selectedType;

  const AddCategoryView({
    super.key,
    required this.selectedType,
  });

  @override
  State<AddCategoryView> createState() => _AddCategoryViewState();
}

class _AddCategoryViewState extends State<AddCategoryView> {
  final TextEditingController nameController = TextEditingController();

  late String selectedType;

  Color selectedColor = const Color(0xFF0F766E);

  final List<Color> colors = [
    const Color(0xFF0F766E),
    const Color(0xFF16A34A),
    const Color(0xFF059669),
    const Color(0xFF0284C7),
    const Color(0xFF2563EB),
    const Color(0xFF6366F1),
    const Color(0xFF8B5CF6),
    const Color(0xFFD97706),
    const Color(0xFFEA580C),
    const Color(0xFFE11D48),
    const Color(0xFFE5484D),
    const Color(0xFF64748B),
  ];

  @override
  void initState() {
    super.initState();
    selectedType = widget.selectedType;
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  void saveCategory() {
    final name = nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter category name'),
        ),
      );
      return;
    }
    if (selectedType.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a type')),
      );
      return;
    }

    Navigator.pop(
      context,
      CategoryData(
        name: name,
        type: selectedType,
        color: selectedColor,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              height: 64,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Add Category',
                    style: TextStyle(
                      color: Color(0xFF191C1E),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            // Page Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Live Preview
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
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
                      child: Center(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            const Text(
                              'LIVE PREVIEW',
                              style: TextStyle(
                                color: Color(0xFF55615F),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.6,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF2F4F6),
                                borderRadius: BorderRadius.circular(9999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: selectedColor,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      nameController.text.isEmpty
                                          ? 'Category Name'
                                          : nameController.text,
                                      style: const TextStyle(
                                        color: Color(0xFF191C1E),
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    selectedType,
                                    style: const TextStyle(
                                      color: Color(0xFF5B6765),
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Type
                    const Text(
                      'Type',
                      style: TextStyle(
                        color: Color(0xFF191C1E),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 8),

                    TransactionTypeSelector(
                      selectedType: selectedType,
                      onChanged: (value) {
                        setState(() {
                          selectedType = value;
                        });
                      },
                    ),

                    const SizedBox(height: 24),

                    // Category Name
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Category Name',
                          style: TextStyle(
                            color: Color(0xFF191C1E),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '${nameController.text.length} / 24',
                          style: const TextStyle(
                            color: Color(0xFF55615F),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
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
                        controller: nameController,
                        maxLength: 24,
                        onChanged: (_) {
                          setState(() {});
                        },
                        decoration: const InputDecoration(
                          hintText: 'e.g., Gym & Fitness',
                          counterText: '',
                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Choose Color
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Choose Color',
                          style: TextStyle(
                            color: Color(0xFF191C1E),
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Text(
                          '#${selectedColor.value.toRadixString(16).substring(2).toUpperCase()}',
                          style: const TextStyle(
                            color: Color(0xFF55615F),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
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
                      child: Wrap(
                        spacing: 16,
                        runSpacing: 16,
                        children: colors.map((color) {
                          final isSelected = selectedColor == color;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedColor = color;
                              });
                            },
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                              ),
                              child: isSelected
                                  ? const Icon(
                                Icons.check,
                                color: Colors.white,
                              )
                                  : null,
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: saveCategory,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F766E),
                          foregroundColor: Colors.white,
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9999),
                          ),
                        ),
                        child: const Text(
                          'Save Category',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
