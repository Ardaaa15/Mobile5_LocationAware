import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:typed_data';

class AddressService {
  final supabase = Supabase.instance.client;

  Future<String?> uploadPhoto(Uint8List bytes) async {
    try {
      final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';

      final response = await supabase.storage
          .from('address_photos')
          .uploadBinary(
            fileName,
            bytes,
            fileOptions: const FileOptions(contentType: 'image/jpeg'),
          );

      if (response.isEmpty) return null;

      return supabase.storage
          .from('address_photos')
          .getPublicUrl(fileName);
    } catch (e) {
      print('Upload Error: $e');
      return null;
    }
  }

  Future<void> addAddress({
    required String nama,
    required String noHp,
    required String alamat,
    String? catatan,
    String? fotoUrl,
  }) async {
    final userId = supabase.auth.currentUser!.id;

    await supabase.from('addresses').insert({
      'user_id': userId,
      'nama_penerima': nama,
      'no_hp': noHp,
      'alamat_lengkap': alamat,
      'catatan': catatan,
      'foto_url': fotoUrl,
    });
  }

  Future<List<dynamic>> getUserAddresses() async {
    final userId = supabase.auth.currentUser!.id;

    return await supabase
        .from('addresses')
        .select()
        .eq('user_id', userId);
  }
}
