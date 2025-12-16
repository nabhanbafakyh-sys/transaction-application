import 'package:hive/hive.dart';

part 'transaction_model.g.dart';

@HiveType(typeId: 1)
class Transactionmodel extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  double amount;

  @HiveField(2)
  String type;

  @HiveField(3)
  String category;

  @HiveField(4)
  DateTime date;

  Transactionmodel({
    required this.title,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
  });
}


  