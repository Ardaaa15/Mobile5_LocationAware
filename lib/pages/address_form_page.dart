import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/address_controllers.dart';
import 'address_list_page.dart';

class AddressFormPage extends StatefulWidget {
  final bool isEdit;
  const AddressFormPage({super.key, this.isEdit = false});

  @override
  State<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends State<AddressFormPage> {
  final AddressController controller = Get.find<AddressController>();

  @override
  Widget build(BuildContext context) {
    final paddingTop = MediaQuery.of(context).padding.top;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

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
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SafeArea(
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white,
                        size: 26,
                      ),
                      onPressed: () => Get.back(),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      widget.isEdit ? "Edit Alamat" : "Tambah Alamat",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // BODY GLASS
            Expanded(
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(isDark ? 0.1 : 0.12),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(26),
                    topRight: Radius.circular(26),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    children: [
                      buildGlassTextField(
                        controller.namaCtrl,
                        "Nama Penerima",
                        isDark: isDark,
                      ),
                      const SizedBox(height: 16),
                      buildGlassTextField(
                        controller.hpCtrl,
                        "No HP",
                        keyboard: TextInputType.phone,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 16),
                      buildGlassTextField(
                        controller.alamatCtrl,
                        "Alamat Lengkap",
                        maxLines: 3,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 16),
                      buildGlassTextField(
                        controller.catatanCtrl,
                        "Catatan (opsional)",
                        maxLines: 2,
                        isDark: isDark,
                      ),
                      const SizedBox(height: 26),

                      // FOTO
                      Obx(() {
                        final foto = controller.fotoPreview.value;
                        final editing = controller.editingAddress.value;

                        Widget imageWidget;
                        if (foto != null) {
                          imageWidget = ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.memory(
                              foto,
                              width: 160,
                              height: 160,
                              fit: BoxFit.cover,
                            ),
                          );
                        } else if (editing?.fotoUrl != null &&
                            editing!.fotoUrl!.isNotEmpty) {
                          imageWidget = ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.network(
                              editing.fotoUrl!,
                              width: 160,
                              height: 160,
                              fit: BoxFit.cover,
                              errorBuilder: (context, err, st) =>
                                  const Icon(Icons.image,
                                      color: Colors.white54, size: 160),
                            ),
                          );
                        } else {
                          imageWidget = const SizedBox.shrink();
                        }

                        return Column(
                          children: [
                            if (imageWidget is! SizedBox) imageWidget,
                            const SizedBox(height: 14),
                            glassButton(
                              label: "Tambah Foto",
                              onTap: controller.pickPhoto,
                              isDark: isDark,
                            ),
                          ],
                        );
                      }),

                      const SizedBox(height: 32),

                      // SIMPAN
                      glassButton(
                        label: "Simpan",
                        full: true,
                        onTap: () async {
                          await controller.saveAddress(
                            isEdit: widget.isEdit,
                          );
                          Get.off(() => const AddressListPage());
                        },
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // TEXTFIELD GLASS
  Widget buildGlassTextField(
    TextEditingController controller,
    String label, {
    TextInputType keyboard = TextInputType.text,
    int maxLines = 1,
    bool isDark = true,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboard,
      style: const TextStyle(color: Colors.white),
      cursorColor: Colors.white,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white.withOpacity(0.9)),
        filled: true,
        fillColor: Colors.white.withOpacity(isDark ? 0.12 : 0.15),
        enabledBorder: OutlineInputBorder(
          borderSide:
              BorderSide(color: Colors.white.withOpacity(isDark ? 0.25 : 0.3)),
          borderRadius: BorderRadius.circular(14),
        ),
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(color: Colors.white.withOpacity(0.9)),
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  // BUTTON GLASS
  Widget glassButton({
    required String label,
    required VoidCallback onTap,
    bool full = false,
    bool isDark = true,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: full ? double.infinity : null,
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 22),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(isDark ? 0.18 : 0.2),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: Colors.white.withOpacity(isDark ? 0.3 : 0.35),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.15),
              blurRadius: 12,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
