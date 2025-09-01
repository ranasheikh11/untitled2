import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:untitled2/controller/chat_controller.dart';

// Model class for your API response
class RegisterResponse {
  final String jwtToken;
  final String chatToken;
  final bool agoraUserCreated;
  final User user;

  RegisterResponse({
    required this.jwtToken,
    required this.chatToken,
    required this.agoraUserCreated,
    required this.user,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) {
    return RegisterResponse(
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
class RegisterController extends GetxController {
  var isLoading = false.obs;
  var registerResponse = Rxn<RegisterResponse>();
  var errorMessage = ''.obs;

  Future<void> registerUser(String name, String email, String password) async {
    isLoading.value = true;
    errorMessage.value = '';

    final url = Uri.parse('http://10.0.2.2:5000/api/auth/register');
    final body = jsonEncode({
      "name": name,
      "email": email,
      "password": password,
    });

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      if (response.statusCode == 200 || response.statusCode == 201) {

        final data = jsonDecode(response.body);
        registerResponse.value = RegisterResponse.fromJson(data);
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
}
