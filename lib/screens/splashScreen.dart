import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled2/controller/get_chat_token.dart';

import 'bottom_navigation_bar.dart';
import 'login_screen.dart';

class SplashController extends GetxController {

  @override
  void onInit() {
    super.onInit();
    _checkToken();

  }

  Future<void> _checkToken() async {
    await Future.delayed(const Duration(seconds: 3)); // splash delay
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString("jwtToken");

    if (token == null || token.isEmpty) {
      Get.off(() => LoginScreen());
    } else {
      Get.off(() => BottomNavScreen());
    }
  }
}

class SplashScreen extends StatelessWidget {
  final SplashController controller = Get.put(SplashController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(Icons.flash_on, size: 100, color: Colors.white),
            SizedBox(height: 20),
            Text(
              "My App",
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            )
          ],
        ),
      ),
    );
  }
}
