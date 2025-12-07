import 'package:hive/hive.dart';

part 'operation.g.dart';

@HiveType(typeId: 0)
class Operation extends HiveObject {
  @HiveField(0)
  String type; // 'sale' или 'expense'

  @HiveField(1)
  double amount;

  @HiveField(2)
  String description;

  @HiveField(3)
  DateTime date;

  Operation({
    required this.type,
    required this.amount,
    required this.description,
    required this.date,
  });
}