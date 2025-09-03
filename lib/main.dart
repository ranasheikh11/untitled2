import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:untitled2/screens/bottom_navigation_bar.dart';
import 'package:untitled2/screens/sign_up_screen.dart';
import 'package:untitled2/screens/splashScreen.dart';

class AgoraChatConfig {
  static const String appKey = "611376711#1596129";
}


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(BottomNavController());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Agora Chat Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: SplashScreen(),
    );
  }
}

