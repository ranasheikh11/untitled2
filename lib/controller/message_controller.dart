import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'all_user_controller.dart';

class MessageModel {
  final String id;
  final String chatId;
  final String senderId;
  final String receiverId;
  final String message;
  final String type;
  final DateTime createdAt;

  MessageModel({
    required this.id,
    required this.chatId,
    required this.senderId,
    required this.receiverId,
    required this.message,
    required this.type,
    required this.createdAt,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) {
    return MessageModel(
      id: json['_id'] ?? '',
      chatId: json['chatId'] ?? '',
      senderId: json['senderId'] ?? '',
      receiverId: json['receiverId'] ?? '',
      message: json['message'] ?? '',
      type: json['type'] ?? 'text',
      createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    );
  }
}

class MessageController extends GetxController {
  var messages = <MessageModel>[].obs;
  var isLoading = false.obs;

  final AllUsersController allUsersController = Get.put(AllUsersController());


  final String baseUrl = "http://10.0.2.2:5000/api";

  late SharedPreferences prefs;
  late String? myId;
  late String? token;
  late int index = 0;

  @override
  void onInit() async {
    //final user = allUsersController.usersList[index];
    super.onInit();
    initPrefs();
    //fetchMessages(user2: user.id);

  }

  Future<void> initPrefs() async {
    prefs = await SharedPreferences.getInstance();
    myId = prefs.getString('MyId');
    token = prefs.getString('jwtToken');
  }

  /// Send a message
  Future<void> sendMessage({
    required String receiverId,
    required String message,
  }) async {
    try {
      prefs = await SharedPreferences.getInstance();
      myId = prefs.getString('MyId');
      token = prefs.getString('jwtToken');
      final url = Uri.parse("$baseUrl/messages");
      final body = jsonEncode({
        "senderId": myId,
        "receiverId": receiverId,
        "message": message,
        "type": 'text',
      });

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: body,
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        final msg = MessageModel.fromJson(data["message"]);
        messages.add(msg);
        print("✅ Message Sent: ${msg.message}");
      } else {
        print("❌ Send Message Error: ${data['message'] ?? 'Unknown error'}");
      }
    } catch (e) {
      print("💥 Exception sending message: $e");
    }
  }

  Future<void> fetchMessages({
    required String ChatId,
  }) async {
    prefs = await SharedPreferences.getInstance();
   var  myUserId= prefs.getString('MyId');

   print("my user id is $myUserId");
    try {

      isLoading.value = true;
      final url = Uri.parse("$baseUrl/messages/$myUserId/$ChatId");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        final List<dynamic> msgs = data["messages"];
        messages.value = msgs.map((e) => MessageModel.fromJson(e)).toList();
        print("✅ Messages Fetched: ${messages.length}");
        print('all message is $data');
        for (var m in messages) {
          print("${m.senderId} -> ${m.receiverId}: ${m.message}");
        }
      } else {
        print("❌ Fetch Messages Error: ${data['message'] ?? 'Unknown error'}");
      }
    } catch (e) {
      print("💥 Exception fetching messages: $e");
    } finally {
      isLoading.value = false;
    }
  }
}
