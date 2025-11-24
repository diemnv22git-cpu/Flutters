// lib/models/expense.dart
import 'package:hive_flutter/hive_flutter.dart';
part 'expense.g.dart';

@HiveType(typeId: 0)
class Expense extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final double amount;

  @HiveField(3)
  final DateTime date;

  @HiveField(4)
  final int category; // 0: Ăn uống, 1: Đi lại, 2: Mua sắm, 3: Giải trí, 4: Khác

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
  });
}