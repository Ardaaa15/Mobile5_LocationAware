import 'dart:io';
import 'product.dart';

class CartItem {
  final Product product;
  int quantity;
  String? alamat; // alamat pengiriman
  File? photo;    // foto tambahan opsional

  CartItem({
    required this.product,
    required this.quantity,
    this.alamat,
    this.photo,
  });
}
