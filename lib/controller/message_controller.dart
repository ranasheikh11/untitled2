import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled2/controller/my_friend_controller.dart';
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
  var isOnline = false.obs;

  final AllUsersController allUsersController = Get.find<AllUsersController>();
  final MyFriendsController myFriendsController = Get.find<MyFriendsController>();
  final String baseUrl = "https://finalbackend-production-c316.up.railway.app/api";
  ScrollController scrollController = ScrollController();
  late SharedPreferences prefs;
  late String? myId;
  late String? token;
  int index = 0; // Make index configurable

  @override
  void onInit() async {
    super.onInit();
    await initPrefs();
    print("🔹 MessageController initialized");
    print("🔹 MyId: $myId");
    print("🔹 Token: $token");
  }

  Future<void> initPrefs() async {
    prefs = await SharedPreferences.getInstance();
    myId = prefs.getString('MyId');
    token = prefs.getString('jwtToken');
    print("🔹 SharedPreferences Loaded: MyId=$myId, Token=$token");
  }

  /// Set the index for the recipient user
  void setRecipientIndex(int newIndex) {
    if (newIndex >= 0 && newIndex < allUsersController.usersList.length) {
      index = newIndex;
      print("🔹 Recipient index set to: $index");
    } else {
      print("❌ Invalid recipient index: $newIndex");
    }
  }

  /// Send a message
  Future<void> sendMessage({
    required String message,
  }) async {
    if (allUsersController.usersList.isEmpty) {
      print("❌ No users available to send message to.");
      return;
    }

    if (index < 0 || index >= allUsersController.usersList.length) {
      print("❌ Invalid user index: $index");
      return;
    }

    try {
      final friend = myFriendsController.friends[index];
      print("🔹 Sending message to: ${friend.id}");
      print("🔹 MyId: $myId, Token: $token");

      final url = Uri.parse("$baseUrl/messages");
      final body = jsonEncode({
        "senderId": myId,
        "receiverId": friend.id,
        "message": message,
        "type": 'text',
      });

      print("📤 Request Body: $body");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: body,
      );

      print("📥 Response Status: ${response.statusCode}");
      print("📥 Response Body: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        final msg = MessageModel.fromJson(data["message"]);
        //messages.add(msg);
        Future.delayed(Duration(milliseconds: 100), () {
          if (scrollController.hasClients) {
            scrollController.animateTo(
              scrollController.position.maxScrollExtent,
              duration: Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          }
        });
        print("✅ Message Sent: ${msg.message}");
        print("   SenderId: ${msg.senderId}, ReceiverId: ${msg.receiverId}, ChatId: ${msg.chatId}");
      } else {
        print("❌ Send Message Error: ${data['message'] ?? 'Unknown error'}");
      }
    } catch (e) {
      print("💥 Exception sending message: $e");
    }
  }

  String generateChatId(String id1, String id2) {
    final ids = [id1, id2];
    ids.sort(); // sort ascending
    return "${ids[0]}_${ids[1]}";
  }



  /// Fetch messages for a chat
  /// Fetch messages for a chat
  Future<void> fetchMessages({
    required String friendId,
  }) async {
    try {
      prefs = await SharedPreferences.getInstance();
      myId = prefs.getString('MyId');
      token = prefs.getString('jwtToken');

      print("🔹 Fetching messages between: $myId and $friendId");

      isLoading.value = true;
      final url = Uri.parse("$baseUrl/messages/$myId/$friendId");

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );

      print("📥 Response Status: ${response.statusCode}");
      print("📥 Response Body: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 && data["success"] == true) {
        final List<dynamic> msgs = data["messages"];
        messages.value = msgs.map((e) => MessageModel.fromJson(e)).toList();
        print("✅ Messages Fetched: ${messages.length}");
        for (var m in messages) {
          print("   ${m.id} | ${m.senderId} -> ${m.receiverId}: ${m.message} | ChatId: ${m.chatId} | Type: ${m.type}");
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