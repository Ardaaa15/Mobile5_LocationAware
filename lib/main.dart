import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'controllers/auth_controller.dart';
import 'controllers/address_controllers.dart';
import 'controllers/theme_controller.dart';
import 'controllers/network_location_controller.dart';
import 'controllers/gps_location_controller.dart';
import 'controllers/location_controller.dart';

import 'models/address.dart';
import 'models/app_user.dart';
import 'models/pending_operation.dart';

import 'pages/home_page.dart';
import 'pages/login_page.dart';
import 'pages/register_page.dart';
import 'pages/address_list_page.dart';
import 'pages/cart_page.dart';
import 'pages/product_list_page.dart';

import 'views/product_view.dart';
import 'views/network_location_view.dart';
import 'views/gps_location_view.dart';
import 'views/live_location_view.dart';


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Hive init & adapters
  await Hive.initFlutter();
  Hive.registerAdapter(AddressAdapter());
  Hive.registerAdapter(AppUserAdapter());
  Hive.registerAdapter(PendingOperationAdapter());

  await Hive.openBox<Address>('addresses');
  await Hive.openBox<AppUser>('users');
  await Hive.openBox<PendingOperation>('pending_address_ops');
  await Hive.openBox('session');

  // Supabase init
  await Supabase.initialize(
    url: 'https://njmiimhbcvypjxmrxaft.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im5qbWlpbWhiY3Z5cGp4bXJ4YWZ0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjM4MzQ2NzUsImV4cCI6MjA3OTQxMDY3NX0.ol2wlZs8KIBOuvC3ard-DhUddnFdP2NP0li0jW1UXhY',
  );

  // Controllers
  Get.put(AuthController());
  Get.put(AddressController());
  Get.put(NetworkLocationController());
  Get.put(GpsLocationController());
  Get.put(LocationController());

  // ThemeController
  final themeController = ThemeController();
  await themeController.loadTheme();
  Get.put(themeController);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeController = Get.find<ThemeController>();

    return Obx(() => GetMaterialApp(
          title: 'Toko Rian Farah',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            brightness: Brightness.light,
            primarySwatch: Colors.blue,
            scaffoldBackgroundColor: const Color(0xFFEAF4FF),
            cardColor: Colors.white,
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            primarySwatch: Colors.blue,
            scaffoldBackgroundColor: const Color(0xFF121212),
            cardColor: const Color(0xFF1E1E1E),
          ),
          themeMode: themeController.isDarkMode.value
              ? ThemeMode.dark
              : ThemeMode.light,
          initialRoute: '/login',
          getPages: [
            GetPage(name: '/login', page: () => LoginPage()),
            GetPage(name: '/register', page: () => RegisterPage()),
            GetPage(name: '/', page: () => const HomePage()),
            GetPage(name: '/addresses', page: () => const AddressListPage()),
            GetPage(name: '/cart', page: () => const CartPage()),
            GetPage(
                name: '/material',
                page: () => ProductListPage(category: 'material')),
            GetPage(
                name: '/sembako',
                page: () => ProductListPage(category: 'sembako')),
            GetPage(name: '/experiment', page: () => ProductView()),

            // ===== DITAMBAHKAN UNTUK MODUL LOCATION =====
            GetPage(name: '/network-location', page: () => NetworkLocationView()),
            GetPage(name: '/gps-location', page: () => GpsLocationView()),
            GetPage(name: '/live-location', page: () => LiveLocationView()),
          ],
        ));
  }
}