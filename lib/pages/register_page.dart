import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../widgets/loading_overlay.dart';
import '../controllers/theme_controller.dart';
import '../theme/app_theme.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> with SingleTickerProviderStateMixin {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _password2 = TextEditingController();
  final AuthController auth = Get.find();
  final ThemeController themeController = Get.find();

  late AnimationController _anim;
  late Animation<double> opacity;
  late Animation<Offset> slide;

  @override
  void initState() {
    super.initState();
    _anim = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );

    opacity = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _anim, curve: Curves.easeOut),
    );

    slide = Tween<Offset>(begin: const Offset(0, 0.15), end: Offset.zero)
        .animate(CurvedAnimation(parent: _anim, curve: Curves.easeOutCubic));

    _anim.forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDark = themeController.isDarkMode.value;
      final gradient = AppTheme.gradient(isDarkMode: isDark);
      final cardColor = isDark ? AppTheme.darkCard.withOpacity(0.8) : Colors.white.withOpacity(0.15);
      final textColor = isDark ? Colors.white : Colors.white;

      return Scaffold(
        body: Container(
          decoration: BoxDecoration(gradient: gradient),
          child: Center(
            child: FadeTransition(
              opacity: opacity,
              child: SlideTransition(
                position: slide,
                child: Container(
                  padding: const EdgeInsets.all(24),
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(color: Colors.white.withOpacity(0.3)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.15),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      )
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          "Buat Akun",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: textColor.withOpacity(0.95),
                          ),
                        ),
                        const SizedBox(height: 18),
                        _buildTextField(_email, "Email", false, textColor),
                        const SizedBox(height: 20),
                        _buildTextField(_password, "Password", true, textColor),
                        const SizedBox(height: 20),
                        _buildTextField(_password2, "Konfirmasi Password", true, textColor),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: () async {
                              if (_password.text != _password2.text) {
                                Get.snackbar(
                                  "Error",
                                  "Password tidak sama",
                                  backgroundColor: Colors.red,
                                  colorText: Colors.white,
                                );
                                return;
                              }

                              LoadingOverlay.show();
                              await auth.register(_email.text.trim(), _password.text.trim());
                              LoadingOverlay.hide();
                            },
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 14),
                              backgroundColor: isDark ? AppTheme.darkPrimary : Colors.white.withOpacity(0.85),
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              "Register",
                              style: TextStyle(
                                  color: isDark ? Colors.white : Colors.blue,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16),
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () => Get.offAllNamed("/login"),
                          child: const Text(
                            "Sudah punya akun? Login",
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildTextField(TextEditingController c, String label, bool password, Color textColor) {
    return TextField(
      controller: c,
      obscureText: password,
      style: TextStyle(color: textColor),
      cursorColor: textColor,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: textColor.withOpacity(0.9)),
        filled: true,
        fillColor: textColor.withOpacity(0.1),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.white.withOpacity(0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Colors.white),
        ),
      ),
    );
  }
}
