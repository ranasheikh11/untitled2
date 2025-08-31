import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:untitled2/controller/login%20controller.dart';
import 'package:untitled2/controller/token_controller.dart';

import '../main.dart';
import 'all_user_controller.dart';

class ChatController extends GetxController {
  // Token Controller
  //final ChatTokenController chatTokenController = Get.find<ChatTokenController>();
  final AllUsersController allUsersController = Get.find<AllUsersController>();
  final LoginController loginController = Get.find<LoginController>();

  // Chat log
  var logText = <String>[].obs;



  // Text Controllers
  final chatIdController = TextEditingController();
  final messageController = TextEditingController();

  // SDK Initialization
  Future<void> initSDK(String appKey) async {
    ChatOptions options = ChatOptions(appKey: appKey, autoLogin: false);
    await ChatClient.getInstance.init(options);
    await ChatClient.getInstance.startCallback();
    addLog("SDK initialized successfully.");
  }

  // Sign In
  Future<void> signIn() async {
    var userId =loginController.loginResponse.value?.user.id;
    var token = await  loginController.chatToken;
    if (userId!.isEmpty || token!.isEmpty) {
      addLog("Please set up User ID and Token first.");
      return;
    }
    try {
      await ChatClient.getInstance.loginWithToken(userId, token);
      addLog("Logged in as: $userId");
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
  void sendMessage({required String id,bool isGroupChat = false}) {
    final chatId = id;
    final messageContent = messageController.text.trim();
    if (chatId.isEmpty || messageContent.isEmpty) {
      addLog("Recipient ID or message content cannot be empty.");
      return;
    }

    var msg = ChatMessage.createTxtSendMessage(
      targetId: chatId,
      content: messageContent,
      chatType: isGroupChat ? ChatType.GroupChat : ChatType.Chat,
    );

    ChatClient.getInstance.chatManager.sendMessage(msg);
    messageController.clear();
    addLog("Sending message to $chatId...");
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
