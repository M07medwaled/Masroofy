
import 'package:flutter/material.dart';

import 'add_category_view.dart';
import 'edit_category_view.dart';
import '../../Data/Models/category_model.dart' as model;

class CategoriesView extends StatefulWidget {
  const CategoriesView({super.key});

  @override
  State<CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<CategoriesView> {

  List<CategoryData> categories = [
    CategoryData(
      name: 'Food & Drinks',
      type: 'Expense',
      color: const Color(0xFF0F766E),
    ),
    CategoryData(
      name: 'Salary',
      type: 'Income',
      color: const Color(0xFF16A34A),
    ),
    CategoryData(
      name: 'Transportation',
      type: 'Expense',
      color: const Color(0xFF0284C7),
    ),
    CategoryData(
      name: 'Shopping',
      type: 'Expense',
      color: const Color(0xFFD97706),
    ),
  ];

  // Add Category
  void addCategory(CategoryData category) {
    setState(() {
      categories.add(category);
    });
  }

  // Edit Category
  Future<void> editCategory(int index) async {

    CategoryData category = categories[index];

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditCategoryView(
          category: model.CategoryData(
            name: category.name,
            type: category.type,
            color: category.color,
          ),
          hasTransactions: false,
        ),
      ),
    );

    if (!mounted) return;

    if (result is model.CategoryData) {
      setState(() {
        categories[index] = CategoryData(
          name: result.name,
          type: result.type,
          color: result.color,
        );
      });
    }
  }

  // Delete Category
  void deleteCategory(int index) {

    showDialog(
      context: context,
      builder: (dialogContext) {

        return AlertDialog(
          title: const Text('Delete Category'),

          content: Text(
            'Are you sure you want to delete ${categories[index].name}?',
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('Cancel'),
            ),

            TextButton(
              onPressed: () {
                setState(() {
                  categories.removeAt(index);
                });

                Navigator.pop(dialogContext);
              },

              child: const Text(
                'Delete',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FB),

      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FB),
        elevation: 0,

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },

          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.black,
          ),
        ),

        title: const Text(
          'Manage Categories',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            const Text(
              'Organize your transactions',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 25),

            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [

                const Text(
                  'Your Categories',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                Text(
                  '${categories.length} Categories',
                  style: const TextStyle(
                    color: Color(0xFF0F766E),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 15),

            // Categories List
            Expanded(
              child: categories.isEmpty

                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [

                    Icon(
                      Icons.category_outlined,
                      size: 65,
                      color: Colors.grey.shade400,
                    ),

                    const SizedBox(height: 15),

                    const Text(
                      'No Categories Yet',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    const Text(
                      'Add your first category to get started.',
                      style: TextStyle(
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              )

                  : ListView.separated(
                itemCount: categories.length,

                separatorBuilder: (context, index) {
                  return const SizedBox(height: 12);
                },

                itemBuilder: (context, index) {

                  CategoryData category = categories[index];

                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),

                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                    ),

                    child: Row(
                      children: [

                        // Category Color Line
                        Container(
                          width: 4,
                          height: 40,

                          decoration: BoxDecoration(
                            color: category.color,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),

                        const SizedBox(width: 15),

                        // Category Information
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,

                            children: [

                              Text(
                                category.name,
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF191C1E),
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                category.type,
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Edit Button
                        IconButton(
                          onPressed: () {
                            editCategory(index);
                          },

                          icon: const Icon(
                            Icons.edit_outlined,
                            color: Color(0xFF0F766E),
                          ),
                        ),

                        // Delete Button
                        IconButton(
                          onPressed: () {
                            deleteCategory(index);
                          },

                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 15),

            // Add Category Button
            SizedBox(
              width: double.infinity,
              height: 55,

              child: ElevatedButton.icon(
                onPressed: () async {

                  final result = await Navigator.push(
                    context,

                    MaterialPageRoute(
                      builder: (context) => const AddCategoryView(
                        selectedType: '',
                      ),
                    ),
                  );

                  if (!mounted) return;

                  if (result is CategoryData) {
                    addCategory(result);
                  }
                },

                icon: const Icon(Icons.add),

                label: const Text(
                  'Add New Category',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F766E),
                  foregroundColor: Colors.white,

                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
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
