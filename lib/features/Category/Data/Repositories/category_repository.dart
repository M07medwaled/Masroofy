import 'package:supabase_flutter/supabase_flutter.dart';

import '../Models/category_model.dart';

class CategoryRepository {
  final _db = Supabase.instance.client;

  Future<List<CategoryData>> getAll() async {
    final rows =
        await _db.from('categories').select().order('type').order('name');
    return rows.map<CategoryData>((r) => CategoryData.fromJson(r)).toList();
  }

  Future<CategoryData> add(CategoryData c) async {
    final row =
        await _db.from('categories').insert(c.toInsertJson()).select().single();
    return CategoryData.fromJson(row);
  }

  // type isn't updatable (the DB blocks it when the category has transactions)
  Future<void> update(CategoryData c) async {
    await _db
        .from('categories')
        .update({'name': c.name, 'color': c.hexColor}).eq('id', c.id!);
  }

  Future<void> delete(String id) async {
    await _db.from('categories').delete().eq('id', id);
  }

  Future<bool> hasTransactions(String id) async {
    final rows = await _db
        .from('transactions')
        .select('id')
        .eq('category_id', id)
        .limit(1);
    return rows.isNotEmpty;
  }
}