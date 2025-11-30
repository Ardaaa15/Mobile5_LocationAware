import 'dart:io';
import 'package:flutter/material.dart';
import 'models/cart_item.dart';
import 'models/product.dart';

class Cart extends ChangeNotifier {
  static final Cart _instance = Cart._internal();
  factory Cart() => _instance;
  Cart._internal();

  final List<CartItem> _items = [];

  List<CartItem> get items => _items;

  /// Tambah item ke cart
  void addItem(Product product, int quantity, {String? alamat, File? photo}) {
    // Cek apakah product sudah ada di cart
    final index = _items.indexWhere((item) => item.product.id == product.id);
    if (index >= 0) {
      _items[index].quantity += quantity;
      _items[index].alamat = alamat; // update alamat jika ada
      _items[index].photo = photo;   // update photo jika ada
    } else {
      _items.add(
        CartItem(
          product: product,
          quantity: quantity,
          alamat: alamat,
          photo: photo,
        ),
      );
    }

    notifyListeners(); // 🔥 update UI otomatis
  }

  void removeItem(String productId) {
    _items.removeWhere((item) => item.product.id == productId);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }

  double get totalPrice {
    return _items.fold(
      0,
      (sum, item) => sum + item.product.price * item.quantity,
    );
  }
}
