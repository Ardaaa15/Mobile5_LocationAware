import 'package:hive/hive.dart';
import '../models/address.dart';

part 'pending_operation.g.dart';

@HiveType(typeId: 2)
class PendingOperation extends HiveObject {
  @HiveField(0)
  String type; 

  @HiveField(1)
  Address? address; 

  @HiveField(2)
  String? deleteId;

  PendingOperation({
    required this.type,
    this.address,
    this.deleteId,
  });
}
