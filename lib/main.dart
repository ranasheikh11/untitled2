import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:untitled2/controller/token_controller.dart';
import 'package:untitled2/screens/chat_screens.dart';
import 'package:untitled2/screens/login_screen.dart';

class AgoraChatConfig {
  static const String appKey = "611379162#1595145";
  static const String userId = "64249109";
}

final ChatTokenController chatTokenController  = ChatTokenController();

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(ChatTokenController());
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'Agora Chat Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: LoginScreen(),
      //home:  ChatScreen(appKey: AgoraChatConfig.appKey, userId: AgoraChatConfig.userId, token: chatTokenController.token.value,),
    );
  }
}

