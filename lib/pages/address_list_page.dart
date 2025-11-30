import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/address_controllers.dart';
import '../models/address.dart';
import 'address_form_page.dart';

class AddressListPage extends StatefulWidget {
  const AddressListPage({super.key});

  @override
  State<AddressListPage> createState() => _AddressListPageState();
}

class _AddressListPageState extends State<AddressListPage> {
  final AddressController controller = Get.find<AddressController>();

  @override
  void initState() {
    super.initState();
    controller.loadLocalAddresses();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final paddingTop = MediaQuery.of(context).padding.top;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [Color(0xFF0D47A1), Color(0xFF1976D2)]
                : [Color(0xFF0D47A1), Color(0xFF42A5F5)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            // HEADER
            Container(
              height: 90 + paddingTop,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SafeArea(
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Get.back(),
                    ),
                    const SizedBox(width: 8),
                    const Text(
                      'Daftar Alamat',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(isDark ? 0.04 : 0.04),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(22),
                    topRight: Radius.circular(22),
                  ),
                ),
                child: Obx(() {
                  final addresses = controller.addresses;
                  if (addresses.isEmpty) {
                    return const Center(
                        child: Text('Belum ada alamat',
                            style: TextStyle(color: Colors.white70)));
                  }

                  return ListView.builder(
                    itemCount: addresses.length,
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemBuilder: (context, i) {
                      final address = addresses[i];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(isDark ? 0.12 : 0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: Colors.white.withOpacity(isDark ? 0.12 : 0.12)),
                        ),
                        child: Row(
                          children: [
                            // FOTO
                            Container(
                              width: 76,
                              height: 76,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: Colors.white.withOpacity(0.1),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: address.fotoUrl != null && address.fotoUrl!.isNotEmpty
                                    ? Image.network(
                                        address.fotoUrl!,
                                        fit: BoxFit.cover,
                                        width: 76,
                                        height: 76,
                                        errorBuilder: (context, error, stackTrace) {
                                          return const Icon(Icons.map, color: Colors.white54);
                                        },
                                      )
                                    : const Icon(Icons.map, color: Colors.white54),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(address.namaPenerima,
                                      style: const TextStyle(
                                          color: Colors.white, fontWeight: FontWeight.bold)),
                                  const SizedBox(height: 4),
                                  Text(address.noHp,
                                      style: const TextStyle(color: Colors.white70)),
                                  const SizedBox(height: 4),
                                  Text(address.alamatLengkap,
                                      style: const TextStyle(color: Colors.white70)),
                                  if (address.catatan.isNotEmpty)
                                    Text(address.catatan,
                                        style: const TextStyle(color: Colors.white54, fontStyle: FontStyle.italic)),
                                ],
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.edit, color: Colors.white),
                              onPressed: () {
                                controller.loadAddress(address);
                                Get.to(() => const AddressFormPage(isEdit: true));
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete, color: Colors.white),
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (context) => AlertDialog(
                                    title: const Text('Hapus alamat?'),
                                    content: const Text('Alamat ini akan dihapus permanen.'),
                                    actions: [
                                      TextButton(
                                          onPressed: () => Navigator.pop(context, false),
                                          child: const Text('Batal')),
                                      TextButton(
                                          onPressed: () => Navigator.pop(context, true),
                                          child: const Text('Hapus')),
                                    ],
                                  ),
                                );
                                if (confirm == true) {
                                  await controller.deleteAddress(address.id);
                                }
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  );
                }),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
