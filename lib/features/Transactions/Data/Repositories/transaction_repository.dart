import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../Home/Data/Models/transaction_model.dart';

class TransactionRepository {
  final _db = Supabase.instance.client;

  static String _date(DateTime d) => d.toIso8601String().substring(0, 10);

  Future<List<TransactionModel>> getAll() async {
    final rows = await _db
        .from('transactions')
        .select(
            'id, category_id, category_name, category_color, amount, type, description, transaction_date')
        .order('transaction_date', ascending: false)
        .order('created_at', ascending: false);
    return rows.map<TransactionModel>(TransactionModel.fromJson).toList();
  }

  Future<void> add({
    required String categoryId,
    required double amount,
    required bool isIncome,
    required String description,
    required DateTime date,
  }) async {
    await _db.from('transactions').insert({
      'category_id': categoryId,
      'amount': amount,
      'type': isIncome ? 'income' : 'expense',
      'description': description,
      'transaction_date': _date(date),
    });
  }

  Future<void> update(
    String id, {
    required String categoryId,
    required double amount,
    required bool isIncome,
    required String description,
    required DateTime date,
  }) async {
    await _db.from('transactions').update({
      'category_id': categoryId,
      'amount': amount,
      'type': isIncome ? 'income' : 'expense',
      'description': description,
      'transaction_date': _date(date),
    }).eq('id', id);
  }

  Future<void> delete(String id) async {
    await _db.from('transactions').delete().eq('id', id);
  }
}