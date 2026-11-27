
class TransactionModel {
  final String? title;
  final String? category;
  final double? amount;
  final DateTime? date;
  final bool? isIncome;

  const TransactionModel({
    this.title,
    this.category,
    this.amount,
    this.date,
    this.isIncome,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      title: json['title'] as String?,
      category: json['category'] as String?,
      amount: (json['amount'] as num?)?.toDouble(),
      date: json['date'] != null
          ? DateTime.tryParse(json['date'].toString())
          : null,
      isIncome: json['isIncome'] as bool?,
    );
  }
}
