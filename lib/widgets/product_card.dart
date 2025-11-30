import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/product.dart';
import '../cart.dart';
import '../pages/product_detail_page.dart';
import '../controllers/theme_controller.dart';

class ProductCard extends StatefulWidget {
  final Product product;
  const ProductCard({super.key, required this.product, required bool isDarkMode});

  @override
  State<ProductCard> createState() => _ProductCardState();
}

class _ProductCardState extends State<ProductCard> with TickerProviderStateMixin {
  late final AnimationController _appearController;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  late final AnimationController _hoverController;
  late final Animation<double> _hoverScale;

  late final AnimationController _btnController;
  late final Animation<double> _btnScale;

  double _tapScale = 1.0;
  double _btnTapScale = 1.0;

  final themeController = Get.find<ThemeController>();

  @override
  void initState() {
    super.initState();

    _appearController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    _fade = CurvedAnimation(parent: _appearController, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.96, end: 1.0).animate(
      CurvedAnimation(parent: _appearController, curve: Curves.easeOutBack),
    );
    _appearController.forward();

    _hoverController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _hoverScale = Tween<double>(begin: 1.0, end: 1.03).animate(
      CurvedAnimation(parent: _hoverController, curve: Curves.easeInOut),
    );

    _btnController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _btnScale = Tween<double>(begin: 1.0, end: 1.05).animate(_btnController);
  }

  @override
  void dispose() {
    _appearController.dispose();
    _hoverController.dispose();
    _btnController.dispose();
    super.dispose();
  }

  void _onHover(bool hovering) {
    hovering ? _hoverController.forward() : _hoverController.reverse();
  }

  void _onCardTapDown(TapDownDetails d) => setState(() => _tapScale = 0.98);
  void _onCardTapUp(TapUpDetails d) async {
    await Future.delayed(const Duration(milliseconds: 60));
    setState(() => _tapScale = 1.0);
    _openDetail();
  }
  void _onCardTapCancel() => setState(() => _tapScale = 1.0);

  void _onBtnHover(bool h) => h ? _btnController.forward() : _btnController.reverse();
  void _onBtnTapDown(TapDownDetails d) => setState(() => _btnTapScale = 0.97);
  void _onBtnTapUp(TapUpDetails d) async {
    await Future.delayed(const Duration(milliseconds: 50));
    setState(() => _btnTapScale = 1.0);
    _addToCart();
  }
  void _onBtnTapCancel() => setState(() => _btnTapScale = 1.0);

  void _openDetail() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => ProductDetailPage(product: widget.product),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final fade = CurvedAnimation(parent: animation, curve: Curves.easeIn);
          final scaleAnim = Tween<double>(begin: 0.98, end: 1.0).animate(fade);
          return FadeTransition(opacity: fade, child: ScaleTransition(scale: scaleAnim, child: child));
        },
        transitionDuration: const Duration(milliseconds: 450),
      ),
    );
  }

  void _addToCart() {
    Cart().addItem(widget.product, 1);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("${widget.product.name} ditambahkan ke keranjang"),
        duration: const Duration(milliseconds: 900),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bg = themeController.isDarkMode.value
        ? Colors.white.withAlpha(16)
        : Colors.white.withAlpha(20);

    final border = themeController.isDarkMode.value
        ? Colors.white.withAlpha(24)
        : Colors.white.withAlpha(24);

    return MouseRegion(
      onEnter: (_) => _onHover(true),
      onExit: (_) => _onHover(false),
      child: GestureDetector(
        onTapDown: _onCardTapDown,
        onTapUp: _onCardTapUp,
        onTapCancel: _onCardTapCancel,
        child: AnimatedBuilder(
          animation: Listenable.merge([_appearController, _hoverController]),
          builder: (context, child) {
            final combinedScale = _scale.value * _hoverScale.value * _tapScale;
            return Opacity(
              opacity: _fade.value,
              child: Transform.scale(scale: combinedScale, child: child),
            );
          },
          child: Container(
            width: 240,
            height: 320,
            margin: const EdgeInsets.symmetric(vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: bg,
              border: Border.all(color: border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.12),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Expanded(
                  child: Hero(
                    tag: widget.product.name,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                      child: Image.asset(
                        widget.product.image,
                        fit: BoxFit.cover,
                        width: double.infinity,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    children: [
                      Text(
                        widget.product.name,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: themeController.isDarkMode.value ? Colors.white : const Color(0xFF0D47A1),
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Rp ${widget.product.price.toStringAsFixed(0)}',
                        style: TextStyle(
                          color: themeController.isDarkMode.value
                              ? Colors.white.withOpacity(0.9)
                              : Colors.blue.shade900.withOpacity(0.9),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 10),
                      MouseRegion(
                        onEnter: (_) => _onBtnHover(true),
                        onExit: (_) => _onBtnHover(false),
                        child: GestureDetector(
                          onTapDown: _onBtnTapDown,
                          onTapUp: _onBtnTapUp,
                          onTapCancel: _onBtnTapCancel,
                          child: AnimatedBuilder(
                            animation: _btnController,
                            builder: (context, child) {
                              final s = _btnScale.value * _btnTapScale;
                              return Transform.scale(scale: s, child: child);
                            },
                            child: Container(
                              width: double.infinity,
                              alignment: Alignment.center,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF0D47A1), Color(0xFF1976D2)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.16),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: const Text(
                                "Masukkan Keranjang",
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
