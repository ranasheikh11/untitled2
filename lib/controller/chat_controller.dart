import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled2/controller/all_user_controller.dart';
import 'package:untitled2/controller/message_controller.dart';
import 'package:untitled2/controller/my_friend_controller.dart';

class ChatController extends GetxController {
  var messages = <Map<String, String>>[].obs; // sender + content
  final messageController = TextEditingController();
  var logText = <String>[].obs;
  int index = 0;

  final chatIdController = TextEditingController();
  final AllUsersController allUsersController = Get.put(AllUsersController());
  final MyFriendsController myFriendsController = Get.put(MyFriendsController());

  /// Initialize SDK
  Future<void> initSDK(String appKey) async {
    addLog("Initializing SDK with appKey: $appKey");
    ChatOptions options = ChatOptions(appKey: appKey, autoLogin: false); // Set autoLogin to false
    await ChatClient.getInstance.init(options);
    await ChatClient.getInstance.startCallback();
    addLog("✅ SDK initialized successfully.");
  }

  /// Sign in with token
  Future<void> signIn() async {
    final prefs = await SharedPreferences.getInstance();
    final MyId = prefs.getString('MyId');
    final token = prefs.getString('chatToken');

    addLog("Attempting login...");
    addLog("MyId: $MyId");
    addLog("Token: $token");

    if (MyId == null || MyId.isEmpty || token == null || token.isEmpty) {
      addLog("❌ Please set up User ID and Token first.");
      return;
    }

    try {
      // Check if already logged in
      if (await ChatClient.getInstance.isConnected()) {
        addLog("✅ User is already logged in as: $MyId");
        return;
      }

      await ChatClient.getInstance.loginWithToken(MyId, token);
      addLog("✅ Logged in as: $MyId");
    } on ChatError catch (e) {
      addLog("💥 Login failed: ${e.description}");
    }
  }

  /// Sign Out
  Future<void> signOut() async {
    try {
      await ChatClient.getInstance.logout(true);
      addLog("✅ Signed out successfully.");
    } on ChatError catch (e) {
      addLog("💥 Sign out failed: ${e.description}");
    }
  }

  /// Send a message
  void sendMessage({required String message, bool isGroupChat = false}) async {
    if (allUsersController.usersList.isEmpty) {
      addLog("❌ No users available to send message to.");
      return;
    }

    if (index < 0 || index >= allUsersController.usersList.length) {
      addLog("❌ Invalid user index: $index");
      return;
    }

    final user = allUsersController.usersList[index];

    addLog("Preparing to send message...");
    addLog("Recipient ID: ${user.id}");
    addLog("Message content: $message");

    if (user.id.isEmpty || message.isEmpty) {
      addLog("❌ Recipient ID or message content cannot be empty.");
      return;
    }

    try {
      var msg = ChatMessage.createTxtSendMessage(
        targetId: user.id,
        content: message,
        chatType: isGroupChat ? ChatType.GroupChat : ChatType.Chat,
      );

      addLog("📤 Sending message to ${user.id}...");
      await ChatClient.getInstance.chatManager.sendMessage(msg);
      addLog("✅ Message sent to ${user.id} successfully.");

      // Also send to backend via MessageController
      final msgController = Get.find<MessageController>();
      await msgController.sendMessage(message: message);

      messageController.clear();
    } catch (e) {
      addLog("💥 Exception while sending message: $e");
    }
  }

  /// Add Chat Listeners
  void addChatListener() {
    ChatClient.getInstance.chatManager.addMessageEvent(
      "UNIQUE_HANDLER_ID",
      ChatMessageEvent(
        onSuccess: (msgId, msg) =>
            addLog("✅ Message sent successfully. msgId: $msgId"),
        onError: (msgId, msg, error) =>
            addLog("❌ Message send failed. msgId: $msgId, error: ${error.description}"),
      ),
    );

    ChatClient.getInstance.chatManager.addEventHandler(
      "UNIQUE_HANDLER_ID",
      ChatEventHandler(onMessagesReceived: onMessagesReceived),
    );
    addLog("✅ Chat listeners added.");
  }

  /// Handle received messages
  Future<void> onMessagesReceived(List<ChatMessage> messages) async {
    final msgController = Get.find<MessageController>();
    final prefs = await SharedPreferences.getInstance();
    final MyId = prefs.getString('MyId');

    addLog("📥 Received ${messages.length} messages from SDK.");

    for (var msg in messages) {
      if (msg.body.type == MessageType.TXT) {
        ChatTextMessageBody body = msg.body as ChatTextMessageBody;

        var recivrId = myFriendsController.friends[ index].id
        ;

        // Log detailed info
        addLog("Message details:");
        addLog("  msgId: ${msg.msgId}");
        addLog("  from: ${msg.from}");
        addLog("  to: ${msg.to}");
        addLog("  chatType: ${msg.chatType}");
        addLog("  content: ${body.content}");

        // Add to message controller so UI updates
        msgController.messages.add(MessageModel(
          id: msg.msgId,
          chatId: msgController.messages.isNotEmpty
              ? msgController.messages[0].chatId
              : "${MyId}_${msg.from}",
          senderId: MyId.toString(),
          receiverId: recivrId,
          message: body.content,
          type: 'text',
          createdAt: DateTime.now(),
        ));

        addLog("✅ Message added to local controller.");
      }
    }
  }

  /// Add logs with timestamp
  void addLog(String log) {
    final time = DateTime.now().toString().split(".").first;
    logText.add("$time: $log");
    print("$time: $log"); // Also print to console for debug
  }

  @override
  void onClose() {
    chatIdController.dispose();
    messageController.dispose();
    super.onClose();
  }
}