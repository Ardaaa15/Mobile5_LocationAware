import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';
import 'package:collection/collection.dart';

import '../models/app_user.dart';

class AuthController extends GetxController {
  final Box<AppUser> userBox = Hive.box<AppUser>('users');
  final Box sessionBox = Hive.box('session');
  final supabase = Supabase.instance.client;

  Rxn<AppUser> currentUser = Rxn<AppUser>();

  @override
  void onInit() {
    super.onInit();
    _loadSession();
  }

  void _loadSession() {
    final id = sessionBox.get('userId');
    if (id != null) {
      final user = userBox.get(id);
      if (user != null) currentUser.value = user;
    }
  }

  /// CEK INTERNET
  Future<bool> _isOnline() async {
  try {
    final result = await InternetAddress.lookup("example.com")
        .timeout(const Duration(seconds: 1));

    return result.isNotEmpty;
  } catch (_) {
    return false;
  }
}


  /// SYNC OFFLINE USERS KE SUPABASE
  Future<void> syncOfflineUsers() async {
    for (var u in userBox.values.where((u) => !u.isSynced)) {
      try {
        final res = await supabase.auth.signUp(
          email: u.username,
          password: u.password,
        );

        if (res.user != null) {
          final oldId = u.id;
          u.id = res.user!.id;
          u.isSynced = true;

          await userBox.delete(oldId);
          await userBox.put(u.id, u);
        }
      } catch (_) {}
    }
  }

  /// REGISTER HYBRID
  Future<void> register(String email, String password) async {
    final online = await _isOnline();

    // SIMPAN OFFLINE TERLEBIH DULU
    final tempId = const Uuid().v4();
    final user = AppUser(
      id: tempId,
      username: email,
      password: password,
      isSynced: online,
    );

    await userBox.put(tempId, user);

    if (online) {
      try {
        final res = await supabase.auth.signUp(
          email: email,
          password: password,
        );

        if (res.user != null) {
          await userBox.delete(tempId);
          user.id = res.user!.id;
          user.isSynced = true;
          await userBox.put(user.id, user);
        }
      } catch (_) {}
    }

    Get.snackbar("Sukses", "Akun berhasil dibuat",
        backgroundColor: Colors.green, colorText: Colors.white);

    Get.offAllNamed("/login");
  }

  /// LOGIN HYBRID
  Future<bool> login(String email, String password) async {
    final online = await _isOnline();
    AppUser? user;

    if (online) {
      try {
        final res = await supabase.auth.signInWithPassword(
          email: email,
          password: password,
        );

        if (res.user != null) {
          user = userBox.values.firstWhereOrNull((u) => u.username == email);

          if (user == null) {
            user = AppUser(
              id: res.user!.id,
              username: email,
              password: password,
              isSynced: true,
            );
          } else {
            user.id = res.user!.id;
            user.isSynced = true;
          }

          await userBox.put(user.id, user);
        }
      } catch (_) {}
    }

    // OFFLINE LOGIN fallback
    user ??= userBox.values.firstWhereOrNull(
      (u) => u.username == email && u.password == password,
    );

    if (user != null) {
      currentUser.value = user;
      sessionBox.put("userId", user.id);

      if (online) await syncOfflineUsers();

      Get.offAllNamed("/");
      return true;
    }

    Get.snackbar("Error", "Email atau password salah",
        backgroundColor: Colors.redAccent, colorText: Colors.white);

    return false;
  }

  Future<void> logout() async {
    sessionBox.delete("userId");
    currentUser.value = null;
    try {
      await supabase.auth.signOut();
    } catch (_) {}
    Get.offAllNamed("/login");
  }

  bool get isLoggedIn => currentUser.value != null;
}
