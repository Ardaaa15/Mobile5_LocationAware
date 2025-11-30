import 'dart:typed_data';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:uuid/uuid.dart';
import 'package:hive/hive.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

import '../models/address.dart';
import '../models/pending_operation.dart';
import '../services/address_local_service.dart';
import '../services/address_cloud_service.dart';
import 'auth_controller.dart';

class AddressController extends GetxController {
  final namaCtrl = TextEditingController();
  final hpCtrl = TextEditingController();
  final alamatCtrl = TextEditingController();
  final catatanCtrl = TextEditingController();

  Rxn<Uint8List> fotoPreview = Rxn<Uint8List>();
  final ImagePicker picker = ImagePicker();

  final AddressLocalService localService = AddressLocalService();
  final AddressCloudService cloudService = AddressCloudService();

  final Box<PendingOperation> pendingBox =
      Hive.box<PendingOperation>('pending_address_ops');

  final connectivity = Connectivity();

  RxList<Address> addresses = <Address>[].obs;

  /// currently editing address
  Rxn<Address> editingAddress = Rxn<Address>();

  @override
  void onInit() {
    super.onInit();
    loadLocalAddresses();
    connectivity.onConnectivityChanged.listen((status) {
      if (status != ConnectivityResult.none) syncPending();
    });
  }

  Future<void> loadLocalAddresses() async {
    addresses.value = localService.getAll();
  }

  void clearForm() {
    namaCtrl.clear();
    hpCtrl.clear();
    alamatCtrl.clear();
    catatanCtrl.clear();
    fotoPreview.value = null;
    editingAddress.value = null;
  }

  void loadAddress(Address a) {
    namaCtrl.text = a.namaPenerima;
    hpCtrl.text = a.noHp;
    alamatCtrl.text = a.alamatLengkap;
    catatanCtrl.text = a.catatan;

    editingAddress.value = a;
    fotoPreview.value = null;
  }

  Future<void> pickPhoto() async {
    final XFile? img = await picker.pickImage(source: ImageSource.gallery);
    if (img != null) fotoPreview.value = await img.readAsBytes();
  }

  Future<void> addPending(String type, {Address? address, String? id}) async {
    final op = PendingOperation(type: type, address: address, deleteId: id);
    await pendingBox.add(op);
  }

  Future<void> syncPending() async {
    final ops = pendingBox.values.toList();
    for (final op in ops) {
      try {
        if (op.type == "insert") {
          await cloudService.insert(op.address!);
        } else if (op.type == "update") {
          await cloudService.update(op.address!);
        } else if (op.type == "delete") {
          await cloudService.delete(op.deleteId!);
        }
        await op.delete();
      } catch (_) {}
    }
  }

  /// SAVE ADDRESS (tanpa lokasi)
  Future<void> saveAddress({
    required bool isEdit,
  }) async {
    final nama = namaCtrl.text.trim();
    final hp = hpCtrl.text.trim();
    final alamat = alamatCtrl.text.trim();
    final cat = catatanCtrl.text.trim();

    if (nama.isEmpty || hp.isEmpty || alamat.isEmpty) {
      Get.snackbar('Error', 'Nama, No HP, dan Alamat wajib diisi');
      return;
    }

    final auth = Get.find<AuthController>();
    final currentUser = auth.currentUser.value;
    final userId = currentUser?.id ?? 'local-user';

    final oldAddress = editingAddress.value;
    final id = isEdit ? (oldAddress?.id ?? const Uuid().v4()) : const Uuid().v4();

    String? fotoUrl = oldAddress?.fotoUrl;

    final conn = await connectivity.checkConnectivity();
    final online = conn != ConnectivityResult.none;

    // Upload foto
    if (fotoPreview.value != null) {
      if (online) {
        try {
          final uploaded = await cloudService.uploadPhoto(fotoPreview.value!, id);
          if (uploaded != null && uploaded.isNotEmpty) {
            fotoUrl = uploaded;
          }
        } catch (_) {}
      }
    }

    final address = Address(
      id: id,
      userId: userId,
      namaPenerima: nama,
      noHp: hp,
      alamatLengkap: alamat,
      catatan: cat,
      createdAt: isEdit
          ? (oldAddress?.createdAt ?? DateTime.now())
          : DateTime.now(),
      fotoUrl: fotoUrl,
    );

    // LOCAL SAVE
    if (isEdit) {
      await localService.update(address);
    } else {
      await localService.add(address);
    }

    // CLOUD SAVE + PENDING
    if (online) {
      try {
        if (isEdit) {
          await cloudService.update(address);
        } else {
          await cloudService.insert(address);
        }
      } catch (_) {
        await addPending(isEdit ? 'update' : 'insert', address: address);
      }
    } else {
      await addPending(isEdit ? 'update' : 'insert', address: address);
    }

    clearForm();
    await loadLocalAddresses();

    try {
      Get.back(result: true);
    } catch (_) {}
  }

  Future<void> deleteAddress(String id) async {
    await localService.delete(id);
    final conn = await connectivity.checkConnectivity();
    final online = conn != ConnectivityResult.none;

    if (online) {
      try {
        await cloudService.delete(id);
      } catch (_) {
        await addPending('delete', id: id);
      }
    } else {
      await addPending('delete', id: id);
    }

    await loadLocalAddresses();
  }
}
