import 'package:flutter/foundation.dart';

@immutable
class WalletModel {
  final String id;
  final String userId;
  final String name;
  final String type; // bank, emoney, cash, investment
  final double balance;
  final String color;
  final String icon;
  final bool isDefault;
  final DateTime createdAt;

  const WalletModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.balance,
    this.color = '#38BDF8',
    this.icon = 'account_balance_wallet',
    this.isDefault = false,
    required this.createdAt,
  });

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      name: json['name'] as String,
      type: json['type'] as String,
      balance: (json['balance'] as num).toDouble(),
      color: json['color'] as String? ?? '#38BDF8',
      icon: json['icon'] as String? ?? 'account_balance_wallet',
      isDefault: json['is_default'] as bool? ?? false,
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'name': name,
      'type': type,
      'balance': balance,
      'color': color,
      'icon': icon,
      'is_default': isDefault,
      'created_at': createdAt.toIso8601String(),
    };
  }

  WalletModel copyWith({
    String? id,
    String? userId,
    String? name,
    String? type,
    double? balance,
    String? color,
    String? icon,
    bool? isDefault,
    DateTime? createdAt,
  }) {
    return WalletModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      type: type ?? this.type,
      balance: balance ?? this.balance,
      color: color ?? this.color,
      icon: icon ?? this.icon,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is WalletModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'WalletModel(id: $id, name: $name, balance: $balance)';
}
