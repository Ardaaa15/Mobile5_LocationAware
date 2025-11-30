import 'dart:typed_data';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/address.dart';

class AddressCloudService {
  final supabase = Supabase.instance.client;

  /// Upload foto ke bucket 'address_photos' dan kembalikan public URL
  Future<String?> uploadPhoto(Uint8List bytes, String addressId) async {
    try {
      final filePath = "addresses/$addressId.jpg";

      // Upload ke Supabase storage (overwrite jika sudah ada)
      await supabase.storage
          .from('address_photos')
          .uploadBinary(
            filePath,
            bytes,
            fileOptions: const FileOptions(upsert: true),
          );

      // Ambil public URL langsung
      final publicUrl = supabase.storage.from('address_photos').getPublicUrl(filePath);

      if (publicUrl == null || publicUrl.isEmpty) {
        print('Warning: publicUrl kosong. Pastikan bucket "address_photos" diset PUBLIC di dashboard Supabase.');
        return null;
      }

      print('Foto berhasil diupload: $publicUrl');

      return publicUrl;
    } catch (e, st) {
      print('Gagal upload foto: $e');
      print(st);
      return null;
    }
  }

  /// Insert address baru ke table 'addresses'
  Future<void> insert(Address address) async {
    try {
      // 🆕 latitude & longitude akan otomatis tersimpan karena ada di Address.toMap()
      await supabase.from('addresses').insert(address.toMap());
      print('Alamat berhasil ditambahkan di Supabase');
    } catch (e, st) {
      print('Gagal insert alamat: $e');
      print(st);
      rethrow;
    }
  }

  /// Update address di table 'addresses'
  Future<void> update(Address address) async {
    try {
      // 🆕 latitude & longitude ikut tersimpan di Supabase
      await supabase
          .from('addresses')
          .update(address.toMap())
          .eq("id", address.id);
      print('Alamat berhasil diupdate di Supabase');
    } catch (e, st) {
      print('Gagal update alamat: $e');
      print(st);
      rethrow;
    }
  }

  /// Delete address dari table 'addresses'
  Future<void> delete(String id) async {
    try {
      await supabase.from('addresses').delete().eq("id", id);
      print('Alamat berhasil dihapus dari Supabase');
    } catch (e, st) {
      print('Gagal hapus alamat: $e');
      print(st);
      rethrow;
    }
  }

  /// Ambil semua address dari Supabase
  Future<List<Address>> getAll() async {
    try {
      final result = await supabase.from('addresses').select();
      return (result as List).map((data) => Address.fromMap(data)).toList();
    } catch (e, st) {
      print('Gagal ambil alamat: $e');
      print(st);
      return [];
    }
  }
}
