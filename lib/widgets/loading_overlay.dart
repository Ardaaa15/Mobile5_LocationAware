import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class LoadingOverlay {
  static bool _isShowing = false;

  static void show() {
    if (_isShowing) return;
    _isShowing = true;

    Get.dialog(
      Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(20),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.white30),
              ),
              child: const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 5,
                ),
              ),
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  static void hide() {
    if (_isShowing) {
      _isShowing = false;
      if (Get.isDialogOpen!) Get.back();
    }
  }
}
