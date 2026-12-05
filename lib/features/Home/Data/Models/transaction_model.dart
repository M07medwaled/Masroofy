import 'package:flutter/material.dart';

class TransactionModel {
  final String? id;
  final String? categoryId;
  final String? title; // the description
  final String? category; // category name (saved with the transaction)
  final Color? categoryColor;
  final double? amount;
  final DateTime? date;
  final bool? isIncome;

  const TransactionModel({
    this.id,
    this.categoryId,
    this.title,
    this.category,
    this.categoryColor,
    this.amount,
    this.date,
    this.isIncome,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    final hex = json['category_color'] as String?;
    return TransactionModel(
      id: json['id'] as String?,
      categoryId: json['category_id'] as String?,
      title: json['description'] as String?,
      category: json['category_name'] as String?,
      categoryColor: hex == null
          ? null
          : Color(int.parse('FF${hex.substring(1)}', radix: 16)),
      amount: (json['amount'] as num?)?.toDouble(),
      date: json['transaction_date'] != null
          ? DateTime.tryParse(json['transaction_date'].toString())
          : null,
      isIncome: json['type'] == 'income',
    );
  }
}