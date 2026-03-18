import 'package:flutter/material.dart';

enum TransactionType { income, expense }

enum TransactionCategory {
  // Расходы
  food,
  transport,
  education,
  entertainment,
  shopping,
  housing,
  health,
  sport,
  beauty,
  subscriptions,
  pets,
  supermarket,
  gasStation,
  cafe,
  delivery,
  other,
  // Доходы
  scholarship,
  salary,
  transfer,
  freelance,
  gift,
  cashback,
}

extension TransactionCategoryExtension on TransactionCategory {
  String get title {
    switch (this) {
      case TransactionCategory.food:
        return 'Еда и кафе';
      case TransactionCategory.transport:
        return 'Транспорт';
      case TransactionCategory.education:
        return 'Учёба';
      case TransactionCategory.entertainment:
        return 'Развлечения';
      case TransactionCategory.shopping:
        return 'Покупки';
      case TransactionCategory.housing:
        return 'Жильё';
      case TransactionCategory.health:
        return 'Здоровье';
      case TransactionCategory.sport:
        return 'Спорт';
      case TransactionCategory.beauty:
        return 'Красота';
      case TransactionCategory.subscriptions:
        return 'Подписки';
      case TransactionCategory.pets:
        return 'Питомцы';
      case TransactionCategory.supermarket:
        return 'Супермаркет';
      case TransactionCategory.gasStation:
        return 'Заправка';
      case TransactionCategory.cafe:
        return 'Кафе и рестораны';
      case TransactionCategory.delivery:
        return 'Доставка еды';
      case TransactionCategory.other:
        return 'Прочее';
      case TransactionCategory.scholarship:
        return 'Стипендия';
      case TransactionCategory.salary:
        return 'Подработка';
      case TransactionCategory.transfer:
        return 'Перевод';
      case TransactionCategory.freelance:
        return 'Фриланс';
      case TransactionCategory.gift:
        return 'Подарок';
      case TransactionCategory.cashback:
        return 'Кэшбэк';
    }
  }

  String get emoji {
    switch (this) {
      case TransactionCategory.food:
        return '🍕';
      case TransactionCategory.transport:
        return '🚇';
      case TransactionCategory.education:
        return '📚';
      case TransactionCategory.entertainment:
        return '🎬';
      case TransactionCategory.shopping:
        return '🛍️';
      case TransactionCategory.housing:
        return '🏠';
      case TransactionCategory.health:
        return '💊';
      case TransactionCategory.sport:
        return '🏋️';
      case TransactionCategory.beauty:
        return '💄';
      case TransactionCategory.subscriptions:
        return '📱';
      case TransactionCategory.pets:
        return '🐾';
      case TransactionCategory.supermarket:
        return '🛒';
      case TransactionCategory.gasStation:
        return '⛽';
      case TransactionCategory.cafe:
        return '☕';
      case TransactionCategory.delivery:
        return '🛵';
      case TransactionCategory.other:
        return '📦';
      case TransactionCategory.scholarship:
        return '🎓';
      case TransactionCategory.salary:
        return '💼';
      case TransactionCategory.transfer:
        return '💸';
      case TransactionCategory.freelance:
        return '💻';
      case TransactionCategory.gift:
        return '🎁';
      case TransactionCategory.cashback:
        return '💰';
    }
  }

  Color get color {
    switch (this) {
      case TransactionCategory.food:
        return const Color(0xFFFF6B35);
      case TransactionCategory.transport:
        return const Color(0xFF4ECDC4);
      case TransactionCategory.education:
        return const Color(0xFF45B7D1);
      case TransactionCategory.entertainment:
        return const Color(0xFF96CEB4);
      case TransactionCategory.shopping:
        return const Color(0xFFFF8B94);
      case TransactionCategory.housing:
        return const Color(0xFFFFDD2D);
      case TransactionCategory.health:
        return const Color(0xFFA8E6CF);
      case TransactionCategory.sport:
        return const Color(0xFF7B61FF);
      case TransactionCategory.beauty:
        return const Color(0xFFFF69B4);
      case TransactionCategory.subscriptions:
        return const Color(0xFF5B9BD5);
      case TransactionCategory.pets:
        return const Color(0xFFFFB347);
      case TransactionCategory.supermarket:
        return const Color(0xFF26A65B);
      case TransactionCategory.gasStation:
        return const Color(0xFF6C3483);
      case TransactionCategory.cafe:
        return const Color(0xFFD4A017);
      case TransactionCategory.delivery:
        return const Color(0xFFE67E22);
      case TransactionCategory.other:
        return const Color(0xFFD3D3D3);
      case TransactionCategory.scholarship:
        return const Color(0xFF00C853); // яркий зелёный
      case TransactionCategory.salary:
        return const Color(0xFF00897B); // тёмно-бирюзовый
      case TransactionCategory.transfer:
        return const Color(0xFF43A047); // средний зелёный
      case TransactionCategory.freelance:
        return const Color(0xFF00BCD4); // циан
      case TransactionCategory.gift:
        return const Color(0xFF8BC34A); // лаймовый
      case TransactionCategory.cashback:
        return const Color(0xFFFF8F00); // янтарный
    }
  }

  bool get isIncomeCategory {
    return this == TransactionCategory.scholarship ||
        this == TransactionCategory.salary ||
        this == TransactionCategory.transfer ||
        this == TransactionCategory.freelance ||
        this == TransactionCategory.gift ||
        this == TransactionCategory.cashback;
  }
}

class Transaction {
  final String id;
  final TransactionType type;
  final TransactionCategory category;
  final double amount;
  final String title;
  final String? subtitle;
  final DateTime date;

  const Transaction({
    required this.id,
    required this.type,
    required this.category,
    required this.amount,
    required this.title,
    this.subtitle,
    required this.date,
  });

  bool get isExpense => type == TransactionType.expense;
  bool get isIncome => type == TransactionType.income;
  double get signedAmount => isExpense ? -amount : amount;

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'category': category.name,
        'amount': amount,
        'title': title,
        'subtitle': subtitle,
        'date': date.toIso8601String(),
      };

  factory Transaction.fromJson(Map<String, dynamic> json) => Transaction(
        id: json['id'] as String,
        type: TransactionType.values.firstWhere((e) => e.name == json['type']),
        category: TransactionCategory.values.firstWhere((e) => e.name == json['category']),
        amount: (json['amount'] as num).toDouble(),
        title: json['title'] as String,
        subtitle: json['subtitle'] as String?,
        date: DateTime.parse(json['date'] as String),
      );
}
