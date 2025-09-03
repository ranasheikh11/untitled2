import 'package:get/get.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

import '../model/user_model.dart';

class FindFriendController extends GetxController {
  var isLoading = false.obs;
  var nearbyUsers = <User>[].obs;

  //var nearbyUsers = <AuthResponse>[].obs;

  /// ইউজারের current location fetch করবে
  Future<Position> _getCurrentLocation() async {
    bool serviceEnabled;
    LocationPermission permission;

    // Location service enable check
    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      print("❌ Location services are disabled.");
      return Future.error("Location services are disabled.");
    }

    // Permission check
    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      print("⚠️ Location permission denied, requesting again...");
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        print("❌ Location permission denied again.");
        return Future.error("Location permissions are denied.");
      }
    }

    if (permission == LocationPermission.deniedForever) {
      print("❌ Location permission permanently denied.");
      return Future.error("Location permissions are permanently denied.");
    }

    final pos = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );
    print("📍 Current Location -> lat: ${pos.latitude}, lng: ${pos.longitude}");
    return pos;
  }

  /// API দিয়ে Nearby Friends আনবে
  Future<void> fetchNearbyFriends() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken');
    print("🔑 JWT Token from storage: $token");

    try {
      isLoading.value = true;

      final position = await _getCurrentLocation();

      final url = Uri.parse(
          "https://finalbackend-production-c316.up.railway.app/api/auth/suggestions?lat=${position.latitude}&lng=${position.longitude}&range=200"
      );


      print("🌐 API Request URL: $url");
      print("📩 Request Headers: {Content-Type: application/json, Authorization: Bearer $token}");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token", // যদি token লাগে
        },
      );

      print("📥 Raw Response Status: ${response.statusCode}");
      print("📥 Raw Response Body: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        final List<dynamic> users = data["users"];
        print("✅ Users Fetched: ${users.length}");
        nearbyUsers.value = users.map((e) => User.fromJson(e)).toList();

        for (var u in nearbyUsers) {
          print("👤 User: ${u.name}, Email: ${u.email}, Id: ${u.id}");
        }
      } else {
        print("❌ API Error: ${data["message"] ?? "Something went wrong"}");
        Get.snackbar("Error", data["message"] ?? "Something went wrong");
      }

    } catch (e) {
      print("💥 Exception: $e");
      Get.snackbar("Error", e.toString());
    } finally {
      isLoading.value = false;
      print("🔄 Loading finished");
    }
  }
}
