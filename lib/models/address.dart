import 'package:hive/hive.dart';

part 'address.g.dart';

@HiveType(typeId: 1)
class Address extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String userId;

  @HiveField(2)
  String namaPenerima;

  @HiveField(3)
  String noHp;

  @HiveField(4)
  String alamatLengkap;

  @HiveField(5)
  String catatan;

  @HiveField(6)
  DateTime createdAt;

  @HiveField(7)
  String? fotoUrl;

  Address({
    required this.id,
    required this.userId,
    required this.namaPenerima,
    required this.noHp,
    required this.alamatLengkap,
    required this.catatan,
    required this.createdAt,
    this.fotoUrl,
  });

  factory Address.fromMap(Map<String, dynamic> map) => Address(
        id: map['id'],
        userId: map['user_id'],
        namaPenerima: map['nama_penerima'],
        noHp: map['no_hp'],
        alamatLengkap: map['alamat_lengkap'],
        catatan: map['catatan'],
        createdAt: DateTime.parse(map['created_at']),
        fotoUrl: map['foto_url'],
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'user_id': userId,
        'nama_penerima': namaPenerima,
        'no_hp': noHp,
        'alamat_lengkap': alamatLengkap,
        'catatan': catatan,
        'created_at': createdAt.toIso8601String(),
        'foto_url': fotoUrl,
      };
}
