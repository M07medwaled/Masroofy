
import 'package:flutter/material.dart';

import '../../Data/Models/category_model.dart';

class EditCategoryView extends StatefulWidget {
  final CategoryData category;
  final bool hasTransactions;

  const EditCategoryView({
    super.key,
    required this.category,
    this.hasTransactions = false,
  });

  @override
  State<EditCategoryView> createState() => _EditCategoryViewState();
}

class _EditCategoryViewState extends State<EditCategoryView> {
  late TextEditingController nameController;
  late Color selectedColor;

  final List<Color> colors = [
    const Color(0xFF0F766E),
    const Color(0xFF55615F),
    const Color(0xFF7F4025),
    const Color(0xFF9C573A),
    const Color(0xFF80D5CB),
    const Color(0xFF005C55),
    const Color(0xFFFFB598),
    const Color(0xFF72361B),
    const Color(0xFF2E3132),
    const Color(0xFFD8E5E2),
    const Color(0xFF006A63),
    const Color(0xFFBCC9C6),
  ];

  @override
  void initState() {
    super.initState();

    nameController = TextEditingController(
      text: widget.category.name,
    );

    selectedColor = widget.category.color;
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  void saveChanges() {
    final name = nameController.text.trim();

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter category name'),
        ),
      );
      return;
    }

    final updatedCategory = CategoryData(
      id: widget.category.id,
      name: name,
      type: widget.category.type,
      color: selectedColor,
    );

    Navigator.pop(context, updatedCategory);
  }

  Future<void> deleteCategory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            "Delete '${widget.category.name}'?",
            textAlign: TextAlign.center,
          ),
          content: Text(
            widget.hasTransactions
                ? 'This category has active transactions attached. '
                'Deleting it will reassign its records to Uncategorized.'
                : 'Are you sure you want to delete this category?',
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Keep Category'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text(
                'Confirm Delete',
                style: TextStyle(color: Color(0xFFBA1A1A)),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true && mounted) {
      Navigator.pop(context, 'deleted');
    }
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
                    icon: const Icon(Icons.arrow_back_ios_new),
                  ),
                  const SizedBox(width: 4),
                  const Text(
                    'Edit Category',
                    style: TextStyle(
                      color: Color(0xFF191C1E),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Category Name
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Category Name',
                          style: TextStyle(
                            color: Color(0xFF3E4947),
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
                        onChanged: (value) {
                          setState(() {});
                        },
                        decoration: const InputDecoration(
                          hintText: 'e.g. Groceries',
                          counterText: '',
                          border: InputBorder.none,
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Category Type
                    const Text(
                      'Category Type',
                      style: TextStyle(
                        color: Color(0xFF3E4947),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDEEF0),
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Row(
                        children: [
                          _buildTypeOption('Expense'),
                          _buildTypeOption('Income'),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    if (widget.hasTransactions)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F4F6),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: Color(0xFF5B6765),
                              size: 18,
                            ),
                            SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Category type cannot be changed because '
                                    'this category already has recorded transactions.',
                                style: TextStyle(
                                  color: Color(0xFF5B6765),
                                  fontSize: 12,
                                  height: 1.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 24),

                    // Category Color
                    const Text(
                      'Category Color',
                      style: TextStyle(
                        color: Color(0xFF3E4947),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),

                    const SizedBox(height: 12),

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
                      child: GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: colors.length,
                        gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 6,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 16,
                        ),
                        itemBuilder: (context, index) {
                          final color = colors[index];
                          final isSelected = selectedColor == color;

                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedColor = color;
                              });
                            },
                            child: Container(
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
                        },
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Save Changes
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: saveChanges,
                        icon: const Icon(Icons.check),
                        label: const Text('Save Changes'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0F766E),
                          foregroundColor: Colors.white,
                          elevation: 1,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(9999),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 8),

                    // Delete Category
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: TextButton.icon(
                        onPressed: deleteCategory,
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Color(0xFFBA1A1A),
                        ),
                        label: const Text(
                          'Delete Category',
                          style: TextStyle(
                            color: Color(0xFFBA1A1A),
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

  Widget _buildTypeOption(String type) {
    final isSelected =
        widget.category.type.toLowerCase() == type.toLowerCase();

    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.white : Colors.transparent,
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
        alignment: Alignment.center,
        child: Text(
          type,
          style: TextStyle(
            color: isSelected
                ? const Color(0xFF0F766E)
                : const Color(0xFF55615F),
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
