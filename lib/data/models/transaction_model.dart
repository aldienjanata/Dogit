import 'package:flutter/foundation.dart';

@immutable
class TransactionModel {
  final String id;
  final String userId;
  final String? walletId;
  final String? toWalletId;
  final String? categoryId;
  final String type; // income, expense, transfer
  final double amount;
  final String? note;
  final DateTime date;
  final String? receiptUrl;
  final DateTime createdAt;

  // Joined fields (optional, from database join)
  final String? walletName;
  final String? categoryName;
  final String? categoryIcon;
  final String? categoryColor;

  const TransactionModel({
    required this.id,
    required this.userId,
    this.walletId,
    this.toWalletId,
    this.categoryId,
    required this.type,
    required this.amount,
    this.note,
    required this.date,
    this.receiptUrl,
    required this.createdAt,
    this.walletName,
    this.categoryName,
    this.categoryIcon,
    this.categoryColor,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      walletId: json['wallet_id'] as String?,
      toWalletId: json['to_wallet_id'] as String?,
      categoryId: json['category_id'] as String?,
      type: json['type'] as String,
      amount: (json['amount'] as num).toDouble(),
      note: json['note'] as String?,
      date: DateTime.parse(json['date'] as String),
      receiptUrl: json['receipt_url'] as String?,
      createdAt: DateTime.parse(json['created_at'] as String),
      walletName: json['wallets']?['name'] as String?,
      categoryName: json['categories']?['name'] as String?,
      categoryIcon: json['categories']?['icon'] as String?,
      categoryColor: json['categories']?['color'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      if (walletId != null) 'wallet_id': walletId,
      if (toWalletId != null) 'to_wallet_id': toWalletId,
      if (categoryId != null) 'category_id': categoryId,
      'type': type,
      'amount': amount,
      if (note != null) 'note': note,
      'date': date.toIso8601String(),
      if (receiptUrl != null) 'receipt_url': receiptUrl,
      'created_at': createdAt.toIso8601String(),
    };
  }

  TransactionModel copyWith({
    String? id,
    String? userId,
    String? walletId,
    String? toWalletId,
    String? categoryId,
    String? type,
    double? amount,
    String? note,
    DateTime? date,
    String? receiptUrl,
    DateTime? createdAt,
    String? walletName,
    String? categoryName,
    String? categoryIcon,
    String? categoryColor,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      walletId: walletId ?? this.walletId,
      toWalletId: toWalletId ?? this.toWalletId,
      categoryId: categoryId ?? this.categoryId,
      type: type ?? this.type,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      date: date ?? this.date,
      receiptUrl: receiptUrl ?? this.receiptUrl,
      createdAt: createdAt ?? this.createdAt,
      walletName: walletName ?? this.walletName,
      categoryName: categoryName ?? this.categoryName,
      categoryIcon: categoryIcon ?? this.categoryIcon,
      categoryColor: categoryColor ?? this.categoryColor,
    );
  }

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';
  bool get isTransfer => type == 'transfer';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TransactionModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'TransactionModel(id: $id, type: $type, amount: $amount)';
}
