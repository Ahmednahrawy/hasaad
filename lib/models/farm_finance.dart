import 'dart:convert';

enum FarmExpenseNature { fixed, other }

extension FarmExpenseNatureLabel on FarmExpenseNature {
  String get label => switch (this) {
    FarmExpenseNature.fixed => 'مصروف ثابت',
    FarmExpenseNature.other => 'مصروف آخر',
  };
}

enum FarmExpenseCategory { labor, seeds, fertilizer, irrigation, transport, other }

extension FarmExpenseCategoryLabel on FarmExpenseCategory {
  String get label => switch (this) {
    FarmExpenseCategory.labor => 'أجور العمال',
    FarmExpenseCategory.seeds => 'البذور',
    FarmExpenseCategory.fertilizer => 'الأسمدة',
    FarmExpenseCategory.irrigation => 'الري',
    FarmExpenseCategory.transport => 'النقل',
    FarmExpenseCategory.other => 'أخرى',
  };
}

class FarmExpense {
  const FarmExpense({
    required this.id,
    required this.category,
    required this.nature,
    required this.amount,
    required this.description,
    required this.createdAt,
  });

  final String id;
  final FarmExpenseCategory category;
  final FarmExpenseNature nature;
  final double amount;
  final String description;
  final DateTime createdAt;

  factory FarmExpense.create({
    required FarmExpenseCategory category,
    required FarmExpenseNature nature,
    required double amount,
    String description = '',
    DateTime? createdAt,
  }) {
    if (!amount.isFinite || amount <= 0) {
      throw ArgumentError.value(
        amount,
        'amount',
        'Must be a finite, positive value.',
      );
    }
    final date = createdAt ?? DateTime.now();
    return FarmExpense(
      id: date.microsecondsSinceEpoch.toString(),
      category: category,
      nature: nature,
      amount: amount,
      description: description.trim(),
      createdAt: date,
    );
  }

  Map<String, Object> toJson() => {
    'id': id,
    'category': category.name,
    'nature': nature.name,
    'amount': amount,
    'description': description,
    'createdAt': createdAt.toIso8601String(),
  };

  factory FarmExpense.fromJson(Map<String, dynamic> json) => FarmExpense(
    id: json['id'] as String,
    category: FarmExpenseCategory.values.byName(json['category'] as String),
    nature: FarmExpenseNature.values.byName(json['nature'] as String),
    amount: (json['amount'] as num).toDouble(),
    description: json['description'] as String? ?? '',
    createdAt: DateTime.parse(json['createdAt'] as String),
  );
}

String encodeFarmExpenses(List<FarmExpense> expenses) =>
    jsonEncode(expenses.map((expense) => expense.toJson()).toList());
