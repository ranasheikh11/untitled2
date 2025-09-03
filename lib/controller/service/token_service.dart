import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TokenController extends GetxController {
  var rtcToken = "".obs;
  var rtmToken = "".obs;
  var isLoading = false.obs;

  final String baseUrl = "https://finalbackend-production-c316.up.railway.app/api";

  Future<String> getRtcToken({
    required String channelName,
    required int uid,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString("jwtToken");

      isLoading.value = true;
      final response = await http.post(
        Uri.parse("$baseUrl/token/rtc"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({
          "channelName": channelName,
          "uid": uid,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        rtcToken.value = data["token"];
        print("✅ RTC Token fetched: ${rtcToken.value}");
        return rtcToken.value;
      } else {
        print("❌ RTC token error: ${response.body}");
        return "";
      }
    } catch (e) {
      print("💥 Exception fetching RTC token: $e");
      return "";
    } finally {
      isLoading.value = false;
    }
  }

  /// Get RTM token for Agora Chat SDK
  Future<void> getRtmToken({
    required String account,
    required String authToken,
  }) async {
    try {
      isLoading.value = true;
      final response = await http.post(
        Uri.parse("$baseUrl/token/rtm"),
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $authToken",
        },
        body: jsonEncode({
          "account": account,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        rtmToken.value = data["token"];
        print("✅ RTM Token fetched: ${rtmToken.value}");
      } else {
        print("❌ RTM token error: ${response.body}");
      }
    } catch (e) {
      print("💥 Exception fetching RTM token: $e");
    } finally {
      isLoading.value = false;
    }
  }
}