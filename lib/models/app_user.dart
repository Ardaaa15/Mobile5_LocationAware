import 'package:hive/hive.dart';

part 'app_user.g.dart';

@HiveType(typeId: 10)
class AppUser extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String username;

  @HiveField(2)
  String password;

  @HiveField(3)
  bool isSynced; // true jika sudah tersimpan di Supabase

  AppUser({
    required this.id,
    required this.username,
    required this.password,
    this.isSynced = false,
  });
}
