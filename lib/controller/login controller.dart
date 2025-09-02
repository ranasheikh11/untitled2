import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'chat_controller.dart';

// Model classes
class LoginResponse {
  final String jwtToken;
  final String chatToken;
  final bool agoraUserCreated;
  final User user;

  LoginResponse({
    required this.jwtToken,
    required this.chatToken,
    required this.agoraUserCreated,
    required this.user,
  });

  factory LoginResponse.fromJson(Map<String, dynamic> json) {
    return LoginResponse(
      jwtToken: json['jwtToken'],
      chatToken: json['chatToken'],
      agoraUserCreated: json['agoraUserCreated'],
      user: User.fromJson(json['user']),
    );
  }
}

class User {
  final String id;
  final String name;
  final String email;

  User({required this.id, required this.name, required this.email});

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
    );
  }
}

// GetX Controller
class LoginController extends GetxController {
  var isLoading = false.obs;
  var loginResponse = Rxn<LoginResponse>();
  var errorMessage = ''.obs;

  // Variables to save tokens
  String? jwtToken;
  String? chatToken;
  String? myId;

  final chatcontroller = Get.put(ChatController());


  @override
  void onInit() {
    //chatcontroller.signIn();
    super.onInit();
  }


  Future<void> loginUser(String email, String password) async {
    isLoading.value = true;
    errorMessage.value = '';

    final url = Uri.parse('https://finalbackend-production-c316.up.railway.app/api/auth/login');
    final body = jsonEncode({"email": email, "password": password});

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        Get.find<ChatController>().signIn();
        final data = jsonDecode(response.body);
        loginResponse.value = LoginResponse.fromJson(data);

        if(kDebugMode){
          print('Login successful data is $data');
        }

        // Save tokens in variables
        jwtToken = loginResponse.value!.jwtToken;
        chatToken = loginResponse.value!.chatToken;
        myId = loginResponse.value!.user.id;

        // Save tokens in SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('jwtToken', jwtToken!);
        await prefs.setString('MyId', myId!);
        await prefs.setString('chatToken', chatToken!);

        print('JWT Token: $jwtToken');
        print('Chat Token: $chatToken');
      } else {
        errorMessage.value = 'Error: ${response.statusCode}';
        print('Error: ${response.body}');
      }
    } catch (e) {
      errorMessage.value = 'Exception: $e';
      print('Exception: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Optional: load tokens from SharedPreferences
  Future<void> loadTokens() async {
    final prefs = await SharedPreferences.getInstance();
    jwtToken = prefs.getString('jwtToken');
    chatToken = prefs.getString('chatToken');
  }
}
