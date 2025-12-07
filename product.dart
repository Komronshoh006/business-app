import 'package:hive/hive.dart';

part 'product.g.dart';

@HiveType(typeId: 1)
class Product extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  double price;

  @HiveField(2)
  bool isIncome; // true = продажа, false = расход

  Product({
    required this.name,
    required this.price,
    required this.isIncome,
  });
}