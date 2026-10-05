import 'package:flutter/foundation.dart';

@immutable
class BudgetModel {
  final String id;
  final String userId;
  final String categoryId;
  final double amount;
  final double spent;
  final String period; // monthly, weekly
  final DateTime startDate;
  final DateTime endDate;
  final DateTime createdAt;

  // Joined fields
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;

  const BudgetModel({
    required this.id,
    required this.userId,
    required this.categoryId,
    required this.amount,
    this.spent = 0.0,
    required this.period,
    required this.startDate,
    required this.endDate,
    required this.createdAt,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
  });

  factory BudgetModel.fromJson(Map<String, dynamic> json) {
    return BudgetModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      categoryId: json['category_id'] as String,
      amount: (json['amount'] as num).toDouble(),
      spent: (json['spent'] as num?)?.toDouble() ?? 0.0,
      period: json['period'] as String,
      startDate: DateTime.parse(json['start_date'] as String),
      endDate: DateTime.parse(json['end_date'] as String),
      createdAt: DateTime.parse(json['created_at'] as String),
      categoryName: json['categories']?['name'] as String?,
      categoryIcon: json['categories']?['icon'] as String?,
      categoryColor: json['categories']?['color'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'category_id': categoryId,
      'amount': amount,
      'period': period,
      'start_date': startDate.toIso8601String().split('T').first,
      'end_date': endDate.toIso8601String().split('T').first,
      'created_at': createdAt.toIso8601String(),
    };
  }

  double get percentUsed => amount > 0 ? (spent / amount).clamp(0.0, 1.0) : 0.0;
  double get remaining => (amount - spent).clamp(0, amount);
  bool get isWarning => percentUsed >= 0.7 && percentUsed < 0.9;
  bool get isDanger => percentUsed >= 0.9;

  BudgetModel copyWith({
    String? id,
    String? userId,
    String? categoryId,
    double? amount,
    double? spent,
    String? period,
    DateTime? startDate,
    DateTime? endDate,
    DateTime? createdAt,
    String? categoryName,
    String? categoryIcon,
    String? categoryColor,
  }) {
    return BudgetModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      categoryId: categoryId ?? this.categoryId,
      amount: amount ?? this.amount,
      spent: spent ?? this.spent,
      period: period ?? this.period,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      createdAt: createdAt ?? this.createdAt,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      categoryColor: categoryColor ?? this.categoryColor,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BudgetModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'BudgetModel(id: $id, amount: $amount, spent: $spent)';
}
