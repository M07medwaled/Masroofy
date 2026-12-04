
import 'package:flutter/material.dart';

import '../../../../core/widgets/delete_confirmation_dialog.dart';
import 'add_category_view.dart';
import 'edit_category_view.dart';
import '../../../../core/utils/app_messages.dart';
import '../../Data/Models/category_model.dart';
import '../../Data/Repositories/category_repository.dart';

class CategoriesView extends StatefulWidget {
  const CategoriesView({super.key});

  @override
  State<CategoriesView> createState() => _CategoriesViewState();
}

class _CategoriesViewState extends State<CategoriesView> {
  final _repo = CategoryRepository();
  List<CategoryData> categories = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await _repo.getAll();
      if (!mounted) return;
      setState(() {
        categories = data;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _loading = false);
      showAppMessage(context, dbErrorMessage(e));
    }
  }

  // Add Category
  Future<void> addCategory(CategoryData category) async {
    try {
      await _repo.add(category);
      await _load();
    } catch (e) {
      if (mounted) showAppMessage(context, dbErrorMessage(e));
    }
  }

  // Edit Category
  Future<void> editCategory(int index) async {
    final category = categories[index];

    bool hasTxns = false;
    try {
      hasTxns = await _repo.hasTransactions(category.id!);
    } catch (_) {}
    if (!mounted) return;

    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditCategoryView(
          category: category,
          hasTransactions: hasTxns,
        ),
      ),
    );
    if (!mounted) return;

    try {
      if (result is CategoryData) {
        await _repo.update(result);
        await _load();
      } else if (result == 'deleted') {
        await _repo.delete(category.id!);
        await _load();
      }
    } catch (e) {
      if (mounted) showAppMessage(context, dbErrorMessage(e));
    }
  }

  // Delete Category
  void deleteCategory(int index) {
    final category = categories[index];

    showDialog(
      context: context,
      builder: (dialogContext) {
        return DeleteConfirmationDialog(
          title: 'Delete Category?',
          message:
              'Are you sure you want to delete "${category.name}"? This action cannot be undone.',
          confirmText: 'Delete',
          onConfirm: () async {
            try {
              await _repo.delete(category.id!);
              await _load();
            } catch (e) {
              if (mounted) showAppMessage(context, dbErrorMessage(e));
            }
          },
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
            child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : categories.isEmpty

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
