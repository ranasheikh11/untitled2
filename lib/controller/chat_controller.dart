import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled2/controller/login%20controller.dart';
import 'package:untitled2/controller/token_controller.dart';

import '../main.dart';
import 'all_user_controller.dart';

class ChatController extends GetxController {
  var messages = <Map<String, String>>[].obs; // sender + content
  final messageController = TextEditingController();
  var logText = <String>[].obs;

  final chatIdController = TextEditingController();


  Future<void> initSDK(String appKey) async {
    ChatOptions options = ChatOptions(appKey: appKey, autoLogin: true);
    await ChatClient.getInstance.init(options);
    await ChatClient.getInstance.startCallback();
    addLog("SDK initialized successfully.");
  }

  Future<void> signIn() async {
    final prefs = await SharedPreferences.getInstance();
    final MyId = prefs.getString('MyId');
    final token = prefs.getString('chatToken');
    print('my id is $MyId');
    print('my token is  $token');

    final LoginController loginController = Get.put(LoginController());
    //var token = await  loginController.chatToken;
    if (MyId!.isEmpty || token!.isEmpty) {
      addLog("Please set up User ID and Token first.");
      return;
    }
    try {
      await ChatClient.getInstance.loginWithToken(MyId, token);
      addLog("Logged in as: $MyId");
    } on ChatError catch (e) {
      addLog("Login failed: ${e.description}");
    }
  }

  // Sign Out
  Future<void> signOut() async {
    try {
      await ChatClient.getInstance.logout(true);
      addLog("Signed out successfully.");
    } on ChatError catch (e) {
      addLog("Sign out failed: ${e.description}");
    }
  }

  // Send Message
  void sendMessage({required String id,required  String message, bool isGroupChat = false}) {
    final chatId = id;
   // final messageContent = messageController.text.trim();

    // 1️⃣ Input validation
    if (chatId.isEmpty || message.isEmpty) {
      addLog("❌ Recipient ID or message content cannot be empty.");
      return;
    }

    addLog("✉️ Preparing message for $chatId...");
    addLog("Message content: $message");

    try {
      // 2️⃣ Create message
      var msg = ChatMessage.createTxtSendMessage(
        targetId: chatId,
        content: message,
        chatType: isGroupChat ? ChatType.GroupChat : ChatType.Chat,
      );

      addLog("📤 Sending message...");

      // 3️⃣ Send message
      ChatClient.getInstance.chatManager.sendMessage(msg);
      addLog("✅ Message sent to $chatId successfully.");

      // 4️⃣ Clear input field
      messageController.clear();

      // 5️⃣ Log success
      addLog("✅ Message sent to $chatId successfully.");

    } catch (e) {
      // 6️⃣ Log exception
      addLog("💥 Exception while sending message: $e");
    }
  }

  // Chat Listener
  void addChatListener() {
    ChatClient.getInstance.chatManager.addMessageEvent(
      "UNIQUE_HANDLER_ID",
      ChatMessageEvent(
        onSuccess: (msgId, msg) => addLog("Message sent successfully."),
        onError: (msgId, msg, error) => addLog("Message send failed: ${error.description}"),
      ),
    );

    ChatClient.getInstance.chatManager.addEventHandler(
      "UNIQUE_HANDLER_ID",
      ChatEventHandler(onMessagesReceived: onMessagesReceived),
    );
  }

  void onMessagesReceived(List<ChatMessage> messages) {
    for (var msg in messages) {
      if (msg.body.type == MessageType.TXT) {
        ChatTextMessageBody body = msg.body as ChatTextMessageBody;
        addLog("Received from ${msg.from}: ${body.content}");
      }
    }
  }

  // Log helper
  void addLog(String log) {
    final time = DateTime.now().toString().split(".").first;
    logText.add("$time: $log");
  }

  @override
  void onClose() {
    chatIdController.dispose();
    messageController.dispose();
    super.onClose();
  }
}
