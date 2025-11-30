import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/product.dart';
import '../widgets/product_card.dart';
import '../cart.dart';
import 'cart_page.dart';
import '../controllers/theme_controller.dart';
import '../theme/app_theme.dart';

class ProductListPage extends StatefulWidget {
  final String category;
  const ProductListPage({super.key, required this.category});

  @override
  State<ProductListPage> createState() => _ProductListPageState();
}

class _ProductListPageState extends State<ProductListPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final themeController = Get.find<ThemeController>();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 900),
      vsync: this,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _controller.forward();
    });
    Cart().addListener(_onCartUpdated);
  }

  void _onCartUpdated() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    Cart().removeListener(_onCartUpdated);
    _controller.dispose();
    super.dispose();
  }

  Widget _buildHeader(bool isDark) {
    return Container(
      height: 105,
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        gradient: AppTheme.gradient(isDarkMode: isDark),
      ),
      child: SafeArea(
        bottom: false,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white, size: 26),
              onPressed: () => Navigator.pop(context),
            ),
            Text(
              widget.category == 'material' ? 'Material Bangunan' : 'Sembako',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            Stack(
              alignment: Alignment.topRight,
              children: [
                IconButton(
                  icon: const Icon(Icons.shopping_cart, color: Colors.white, size: 26),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CartPage()),
                    ).then((_) => setState(() {}));
                  },
                ),
                if (Cart().items.isNotEmpty)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: CircleAvatar(
                      radius: 8,
                      backgroundColor: Colors.redAccent,
                      child: Text(
                        Cart().items.length.toString(),
                        style: const TextStyle(fontSize: 10, color: Colors.white),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredProducts =
        demoProducts.where((p) => p.category == widget.category).toList();

    return Obx(() {
      final isDark = themeController.isDarkMode.value;
      final bgColor = isDark ? AppTheme.darkBackground : AppTheme.lightBackground;

      return Scaffold(
        backgroundColor: bgColor,
        body: Column(
          children: [
            _buildHeader(isDark),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    int crossAxisCount;
                    if (constraints.maxWidth >= 1200) {
                      crossAxisCount = 4;
                    } else if (constraints.maxWidth >= 800) {
                      crossAxisCount = 3;
                    } else if (constraints.maxWidth >= 500) {
                      crossAxisCount = 2;
                    } else {
                      crossAxisCount = 1;
                    }

                    return GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      itemCount: filteredProducts.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossAxisCount,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                        childAspectRatio: 0.72,
                      ),
                      itemBuilder: (context, index) {
                        final delay = index * 0.1;
                        return AnimatedBuilder(
                          animation: _controller,
                          builder: (context, child) {
                            final opacity = Tween(begin: 0.0, end: 1.0).animate(
                              CurvedAnimation(
                                parent: _controller,
                                curve: Interval(delay, 1.0, curve: Curves.easeIn),
                              ),
                            );
                            final scale = Tween(begin: 0.9, end: 1.0).animate(
                              CurvedAnimation(
                                parent: _controller,
                                curve: Interval(delay, 1.0, curve: Curves.easeOutBack),
                              ),
                            );
                            return FadeTransition(
                              opacity: opacity,
                              child: ScaleTransition(
                                scale: scale,
                                child: ProductCard(
                                  product: filteredProducts[index],
                                  isDarkMode: isDark, // pastikan ProductCard dukung tema
                                ),
                              ),
                            );
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}
