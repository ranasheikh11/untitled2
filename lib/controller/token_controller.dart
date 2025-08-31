// // chat_token_controller.dart
//
// import 'package:get/get.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
//
// import 'package:untitled2/main.dart';
//
// class ChatTokenController extends GetxController {
//   var token = ''.obs;
//   var isLoading = false.obs;
//   var error = ''.obs;
//
//   final String baseUrl = 'http://10.0.2.2:3000'; // backend URL
//
//   @override
//   onInit() {
//     super.onInit();
//     fetchToken(AgoraChatConfig.userId);
//   }
//
//   // Token fetch function using http
//   Future<void> fetchToken(String user) async {
//     try {
//       isLoading.value = true;
//       error.value = '';
//
//       final response = await http.post(
//         Uri.parse('$baseUrl/chat-token'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'userId': user}),
//       );
//
//       if (response.statusCode == 200) {
//         final data = jsonDecode(response.body);
//         token.value = data['token'] ?? '';
//         print('this is token ${token.value}');
//       } else {
//         error.value = 'Failed to fetch token: ${response.statusCode}';
//       }
//     } catch (e) {
//       error.value = 'Error: $e';
//     } finally {
//       isLoading.value = false;
//     }
//   }
// }
