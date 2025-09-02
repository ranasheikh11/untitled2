import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../model/user_model.dart';

class RegisterController extends GetxController {
  var isLoading = false.obs;

  // Form fields
  var name = ''.obs;
  var email = ''.obs;
  var password = ''.obs;
  var selectedDistrict = ''.obs;

  Rx<AuthResponse?> authResponse = Rx<AuthResponse?>(null);

  // Response
  var user = {}.obs;
  var jwtToken = ''.obs;
  var chatToken = ''.obs;

  // Sample districts list
  final districts = [
    'Dhaka',
    'Mymensingh',
    'Chittagong',
    'Khulna',
    'Rajshahi',
    'Barishal',
    'Sylhet',
    'Rangpur',
    'Comilla'
  ];

  Future<void> registerUser() async {
    if (name.value.isEmpty ||
        email.value.isEmpty ||
        password.value.isEmpty ||
        selectedDistrict.value.isEmpty) {
      Get.snackbar('Error', 'All fields are required');
      return;
    }

    isLoading.value = true;

    try {
      final body = jsonEncode({
        "name": name.value,
        "email": email.value,
        "password": password.value,
        "locationName": "${selectedDistrict.value}, Bangladesh"
      });

      final response = await http.post(
        Uri.parse('https://finalbackend-production-c316.up.railway.app/api/auth/register'),
        headers: {"Content-Type": "application/json"},
        body: body,
      );

      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        authResponse.value = AuthResponse.fromJson(data);
        print('data is $data');
        print('auth response is ${authResponse.value}');
        user.value = data['user'];
        jwtToken.value = data['jwtToken'];
        chatToken.value = data['chatToken'];
        Get.snackbar('Success', 'User registered successfully');
      } else {
        Get.snackbar('Error', data['error'] ?? 'Registration failed');
      }
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}
