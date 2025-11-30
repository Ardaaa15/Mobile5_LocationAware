import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../controllers/theme_controller.dart';
import '../controllers/address_controllers.dart';
import 'cart_page.dart';
import 'address_form_page.dart';
import 'address_list_page.dart';
import '../theme/app_theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.find<AuthController>();
    final themeController = Get.find<ThemeController>();
    final addressController = Get.put(AddressController());

    return Obx(() {
      final isDark = themeController.isDarkMode.value;
      return Scaffold(
        backgroundColor: isDark
            ? AppTheme.darkBackground
            : AppTheme.lightBackground,
        body: Column(
          children: [
            // HEADER
            Container(
              height: 90 + MediaQuery.of(context).padding.top,
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                gradient: AppTheme.gradient(isDarkMode: isDark),
              ),
              child: SafeArea(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      "Toko Rian Farah",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(
                            Icons.shopping_cart,
                            color: Colors.white,
                          ),
                          onPressed: () => Get.to(() => const CartPage()),
                        ),
                        IconButton(
                          icon: Icon(
                            isDark ? Icons.dark_mode : Icons.light_mode,
                            color: Colors.white,
                          ),
                          onPressed: () => themeController.toggleTheme(),
                        ),
                        IconButton(
                          icon: const Icon(Icons.logout, color: Colors.white),
                          onPressed: () {
                            auth.logout();
                            Get.offAllNamed('/login');
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            // ========= MINI ICON LOCATION MENU (PERMINTAAN KAMU) =========
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // NETWORK LOCATION ICON BUTTON
                  InkWell(
                    onTap: () => Get.toNamed('/network-location'),
                    borderRadius: BorderRadius.circular(50),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.blueGrey[800] : Colors.blue[100],
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.network_cell,
                        color: Colors.blue,
                        size: 28,
                      ),
                    ),
                  ),

                  const SizedBox(width: 14),

                  // GPS LOCATION ICON BUTTON
                  InkWell(
                    onTap: () => Get.toNamed('/gps-location'),
                    borderRadius: BorderRadius.circular(50),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.green[900] : Colors.green[100],
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.gps_fixed,
                        color: Colors.green,
                        size: 28,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),

                  // LIVE LOCATION ICON BUTTON
                  InkWell(
                    onTap: () => Get.toNamed('/live-location'),
                    borderRadius: BorderRadius.circular(50),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.orange[900] : Colors.orange[100],
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.location_on,
                        color: Colors.orange,
                        size: 28,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ===============================================================
            const SizedBox(height: 15),

            // CATEGORY CARDS
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 80), // space for FAB
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Wrap(
                      spacing: 30,
                      runSpacing: 30,
                      alignment: WrapAlignment.center,
                      children: [
                        buildCategoryCard(
                          title: "Material Bangunan",
                          image: "assets/material.jpg",
                          onTap: () => Get.toNamed("/material"),
                          isDarkMode: isDark,
                        ),
                        buildCategoryCard(
                          title: "Sembako",
                          image: "assets/sembako.jpg",
                          onTap: () => Get.toNamed("/sembako"),
                          isDarkMode: isDark,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),

        // ================== FAB TAMBAH + DAFTAR ALAMAT ==================
        floatingActionButton: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            FloatingActionButton(
              heroTag: "fab_add_address",
              backgroundColor: isDark ? Colors.blue[700] : Colors.blue,
              onPressed: () {
                addressController.clearForm();
                Get.to(() => const AddressFormPage());
              },
              child: const Icon(Icons.add_location),
              tooltip: "Tambah Alamat",
            ),
            const SizedBox(width: 20),
            FloatingActionButton(
              heroTag: "fab_list_address",
              backgroundColor: isDark ? Colors.green[700] : Colors.green,
              onPressed: () => Get.to(() => const AddressListPage()),
              child: const Icon(Icons.list_alt),
              tooltip: "Daftar Alamat",
            ),
          ],
        ),
      );
    });
  }
}

// ================= CATEGORY CARD =================
class CategoryCard extends StatefulWidget {
  final String title;
  final String image;
  final VoidCallback onTap;
  final bool isDarkMode;

  const CategoryCard({
    super.key,
    required this.title,
    required this.image,
    required this.onTap,
    this.isDarkMode = false,
  });

  @override
  State<CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<CategoryCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
      lowerBound: 0.0,
      upperBound: 0.05,
    );
    _scale = Tween<double>(
      begin: 1.0,
      end: 0.95,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
  }

  void _onHover(bool hover) {
    if (hover) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final cardColor = widget.isDarkMode
        ? AppTheme.darkCard
        : AppTheme.lightCard;
    final textColor = widget.isDarkMode ? Colors.white : AppTheme.lightPrimary;

    return MouseRegion(
      onEnter: (_) => _onHover(true),
      onExit: (_) => _onHover(false),
      child: GestureDetector(
        onTapDown: (_) => _controller.forward(),
        onTapUp: (_) {
          _controller.reverse();
          widget.onTap();
        },
        onTapCancel: () => _controller.reverse(),
        child: AnimatedBuilder(
          animation: _scale,
          builder: (context, child) {
            return Transform.scale(
              scale: _scale.value,
              child: Container(
                width: 220,
                height: 220,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    colors: [
                      cardColor.withOpacity(0.8),
                      cardColor.withOpacity(0.3),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withAlpha(31),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(18),
                        ),
                        child: Image.asset(widget.image, fit: BoxFit.cover),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: const BorderRadius.vertical(
                          bottom: Radius.circular(18),
                        ),
                      ),
                      child: Text(
                        widget.title,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}

Widget buildCategoryCard({
  required String title,
  required String image,
  required VoidCallback onTap,
  bool isDarkMode = false,
}) {
  return CategoryCard(
    title: title,
    image: image,
    onTap: onTap,
    isDarkMode: isDarkMode,
  );
}
