import 'package:hive/hive.dart';
import '../models/address.dart';

class AddressLocalService {
  final Box<Address> _box = Hive.box<Address>('addresses');

  /// Ambil semua alamat
  List<Address> getAll() => _box.values.toList();

  /// Tambah alamat baru
  Future<void> add(Address address) async {
    await _box.put(address.id, address);
  }

  /// Update alamat
  Future<void> update(Address address) async {
    await _box.put(address.id, address);
  }

  /// Hapus alamat
  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
