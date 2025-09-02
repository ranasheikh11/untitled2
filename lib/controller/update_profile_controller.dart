import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:io';

class ProfileController extends GetxController {
  var isLoading = false.obs;
  var name = ''.obs;
  var profileImageUrl = ''.obs;
  var errorMessage = ''.obs;

  @override
  void onInit() {
    super.onInit();
    loadProfileFromPrefs();
  }

  // Load name & image from SharedPreferences
  Future<void> loadProfileFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    name.value = prefs.getString('name') ?? '';
    profileImageUrl.value = prefs.getString('profileImage') ?? '';
    print("🔹 Loaded profile from prefs: ${name.value}, ${profileImageUrl.value}");
  }

  // Update profile with optional new name & image
  Future<void> updateProfile({String? newName, File? newImage}) async {
    isLoading.value = true;
    errorMessage.value = '';

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken') ?? '';

    final url = Uri.parse("https://finalbackend-production-c316.up.railway.app/api/friend/update");

    try {
      print("➡ Updating profile with name: $newName, image: ${newImage?.path}");

      var request = http.MultipartRequest('PUT', url);
      request.headers['Authorization'] = 'Bearer $token';

      if (newName != null) request.fields['name'] = newName;
      if (newImage != null) {
        request.files.add(await http.MultipartFile.fromPath('image', newImage.path));
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print("⬅ Response status: ${response.statusCode}");
      print("⬅ Response body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        name.value = data['user']['name'] ?? '';
        profileImageUrl.value = data['user']['profileImage'] ?? '';

        // Save to SharedPreferences
        prefs.setString('name', name.value);
        prefs.setString('profileImage', profileImageUrl.value);

        print("✅ Profile updated successfully");
      } else {
        final data = jsonDecode(response.body);
        errorMessage.value = data['error'] ?? "Error updating profile";
        print("❌ Failed to update profile: ${errorMessage.value}");
      }
    } catch (e) {
      errorMessage.value = "Exception: $e";
      print("⚠ Exception updating profile: $e");
    } finally {
      isLoading.value = false;
      print("⏹ Update profile request finished");
    }
  }

  // Logout: clear SharedPreferences
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    print("🛑 User logged out, SharedPreferences cleared");
    // Navigate to login screen
    Get.offAllNamed('/login');
  }
}
