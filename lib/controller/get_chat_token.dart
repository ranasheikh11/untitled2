import 'dart:convert';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GetChatTokenController extends GetxController {
  var chatToken = "".obs;
  final _logger = Logger();


  @override
  void onInit() {
    getToken();
    super.onInit();
  }

  Future<void> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final currentUserId = prefs.getString('MyId');
    _logger.i("Attempting to fetch Agora token for user: $currentUserId");

    try {
      // Pass the userId as a query parameter in the URL
      final res = await http.get(Uri.parse("https://finalbackend-production-c316.up.railway.app/api/auth/agora-token?userId=$currentUserId"));

      if (res.statusCode == 200) {
        var data = jsonDecode(res.body);
        chatToken.value = data['token'];
        _logger.d("Agora token successfully fetched and set.");
      } else {
        _logger.e("Failed to fetch Agora token. Status code: ${res.statusCode}");
        _logger.e("Response body: ${res.body}");
      }
    } catch (e) {
      _logger.e("An exception occurred while fetching the token: $e");
    }
  }
}
