import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class MyFriendsController extends GetxController {
  var isLoading = false.obs;
  var friends = <MyFriend>[].obs;
  var errorMessage = ''.obs;
  var isOnline = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchMyFriends();
  }

  // Fetch all friends
  Future<void> fetchMyFriends() async {
    isLoading.value = true;
    errorMessage.value = '';
    friends.clear();

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken') ?? '';

    final url = Uri.parse("https://finalbackend-production-c316.up.railway.app/api/friend/my-friends");

    try {
      print("➡ Fetching my friends with token: $token");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      print("⬅ Status: ${response.statusCode}");
      print("⬅ Body: ${response.body}");

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final list = data['friends'] as List<dynamic>;

        friends.value = list.map((json) => MyFriend.fromJson(json)).toList();
        print("✅ Fetched ${friends.length} friends");
      } else if (response.statusCode == 401) {
        errorMessage.value = "Unauthorized. Please login again.";
      } else {
        errorMessage.value = "Error: ${response.statusCode}";
      }
    } catch (e) {
      errorMessage.value = "Exception: $e";
      print("⚠ Exception fetching friends: $e");
    } finally {
      isLoading.value = false;
      print("⏹ Finished fetching friends");
    }
  }
}

// Friend model
class MyFriend {
  final String id;
  final String name;
  final String email;
  final String? profileImage;

  MyFriend({
    required this.id,
    required this.name,
    required this.email,
    this.profileImage,
  });

  factory MyFriend.fromJson(Map<String, dynamic> json) {
    return MyFriend(
      id: json['id'],
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      profileImage: json['profileImage'],
    );
  }
}
