import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AppUser {
  final String id;
  final String name;
  final String email;
  final DateTime createdAt;

  AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  factory AppUser.fromJson(Map<String, dynamic> json) {
    return AppUser(
      id: json['_id'],
      name: json['name'],
      email: json['email'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}


class AllUsersController extends GetxController {
  var isLoading = false.obs;
  var usersList = <AppUser>[].obs;
  var errorMessage = ''.obs;
  @override
  onInit() {
    super.onInit();
    fetchAllUsers();
  }

  Future<void> fetchAllUsers() async {
    isLoading.value = true;
    errorMessage.value = '';

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('jwtToken');



      if (token == null) {
        errorMessage.value = "Token not found!";
        isLoading.value = false;
        return;
      }

      final url = Uri.parse('https://finalbackend-production-c316.up.railway.app/api/auth/all-users');
      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        List<AppUser> loadedUsers = [];
        for (var u in data['users']) {
          loadedUsers.add(AppUser.fromJson(u));
        }
        usersList.value = loadedUsers;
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
