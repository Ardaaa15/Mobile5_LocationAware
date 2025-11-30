import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../cart.dart';
import '../models/cart_item.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cartItems = Cart().items;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [Color(0xFF0D47A1), Color(0xFF1976D2)]
                : [Color(0xFF0D47A1), Color(0xFF1976D2)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Column(
          children: [
            Container(
              height: 90 + MediaQuery.of(context).padding.top,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SafeArea(
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.arrow_back, color: theme.colorScheme.onPrimary),
                      onPressed: () => Get.back(),
                    ),
                    const SizedBox(width: 8),
                    const Text('Keranjang',
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold)),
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
                  borderRadius: const BorderRadius.only(topLeft: Radius.circular(22), topRight: Radius.circular(22)),
                ),
                child: cartItems.isEmpty
                    ? const Center(child: Text('Keranjang kosong', style: TextStyle(color: Colors.white70)))
                    : ListView.builder(
                        itemCount: cartItems.length,
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemBuilder: (context, i) {
                          final item = cartItems[i];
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
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(10),
                                  child: Image.asset(item.product.image, width: 76, height: 76, fit: BoxFit.cover),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(item.product.name,
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                      const SizedBox(height: 6),
                                      Text('Rp ${item.product.price.toStringAsFixed(0)}',
                                          style: TextStyle(color: Colors.white.withOpacity(0.9))),
                                      const SizedBox(height: 10),
                                      Row(
                                        children: [
                                          IconButton(
                                              icon: const Icon(Icons.remove, color: Colors.white),
                                              onPressed: () {
                                                setState(() {
                                                  if (item.quantity > 1) {
                                                    item.quantity -= 1;
                                                  } else {
                                                    Cart().removeItem(item.product.id);
                                                  }
                                                });
                                              }),
                                          Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.08),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: Text(item.quantity.toString(),
                                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                                          ),
                                          IconButton(
                                              icon: const Icon(Icons.add, color: Colors.white),
                                              onPressed: () {
                                                setState(() {
                                                  item.quantity += 1;
                                                });
                                              }),
                                        ],
                                      )
                                    ],
                                  ),
                                ),
                                Text('Rp ${(item.product.price * item.quantity).toStringAsFixed(0)}',
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              ],
                            ),
                          );
                        },
                      ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: cartItems.isNotEmpty
          ? Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(isDark ? 0.12 : 0.12),
                border: Border(top: BorderSide(color: Colors.white.withOpacity(isDark ? 0.06 : 0.06))),
              ),
              child: SafeArea(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                            child: Text('Total: Rp ${Cart().totalPrice.toStringAsFixed(0)}',
                                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                Cart().clear();
                              });
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                                  content: Text('Keranjang dikosongkan'), duration: Duration(seconds: 1)));
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF0D47A1),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Kosongkan Keranjang', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                content: Text(
                                    'Berhasil membeli ${cartItems.length} item. Total: Rp ${Cart().totalPrice.toStringAsFixed(0)}'),
                                duration: const Duration(seconds: 2),
                              ));
                              setState(() {
                                Cart().clear();
                              });
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF1976D2),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                            child: const Text('Beli Sekarang', style: TextStyle(color: Colors.white)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}
