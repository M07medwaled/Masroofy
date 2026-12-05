import 'package:flutter/material.dart';

class CategoryData {
  final String? id;
  final String name;
  final String type; // 'Expense' | 'Income' (as shown in the UI)
  final Color color;

  CategoryData({
    this.id,
    required this.name,
    required this.type,
    required this.color,
  });

  String get dbType => type.toLowerCase();

  String get hexColor =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  factory CategoryData.fromJson(Map<String, dynamic> json) {
    return CategoryData(
      id: json['id'] as String,
      name: json['name'] as String,
      type: json['type'] == 'income' ? 'Income' : 'Expense',
      color: Color(
        int.parse('FF${(json['color'] as String).substring(1)}', radix: 16),
      ),
    );
  }

  Map<String, dynamic> toInsertJson() => {
        'name': name,
        'type': dbType,
        'color': hexColor,
      };
}