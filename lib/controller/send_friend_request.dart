import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import 'all_user_controller.dart';

class FriendRequestController extends GetxController {
  var isLoading = false.obs;
  var message = ''.obs;

  // Call this to send friend request
  Future<void> sendFriendRequest(String id) async {
    isLoading.value = true;
    message.value = '';

    final allUserController = Get.find<AllUsersController>();
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken') ?? '';

    final url = Uri.parse("https://finalbackend-production-c316.up.railway.app/api/friend/friend-request");

    try {
      // Log before request
      print("➡ Sending friend request to userId: $id with token: $token");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token", // token use
        },
        body: jsonEncode({
          "receiverId": id,
        }),
      );

      // Log raw response
      print("⬅ Response status: ${response.statusCode}");
      print("⬅ Response body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        message.value = data['message'] ?? "Request sent successfully";
        print("✅ Friend request successful: ${message.value}");
      } else {
        message.value = "Error: ${response.statusCode}";
        print("❌ Error sending friend request: ${response.statusCode}");
      }
    } catch (e) {
      message.value = "Exception: $e";
      print("⚠ Exception sending friend request: $e");
    } finally {
      isLoading.value = false;
      print("⏹ Request finished for userId: $id");
    }
  }
}
