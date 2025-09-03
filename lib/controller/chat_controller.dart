import 'package:agora_chat_sdk/agora_chat_sdk.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled2/controller/all_user_controller.dart';
import 'package:untitled2/controller/get_chat_token.dart';
import 'package:untitled2/controller/message_controller.dart';
import 'package:untitled2/controller/my_friend_controller.dart';

class ChatController extends GetxController {
  var messages = <Map<String, String>>[].obs; // sender + content
  final messageController = TextEditingController();
  var logText = <String>[].obs;
  ScrollController scrollController = ScrollController();
  int index = 0;

  final chatIdController = TextEditingController();
  final AllUsersController allUsersController = Get.put(AllUsersController());
  final MyFriendsController myFriendsController = Get.put(MyFriendsController());
  final GetChatTokenController getChatTokenController = Get.put(GetChatTokenController());




  /// Request camera and microphone permissions
  Future<bool> requestPermissions() async {
    Map<Permission, PermissionStatus> statuses = await [
      Permission.camera,
      Permission.microphone,
    ].request();

    bool allGranted = statuses.values.every((status) => status.isGranted);

    if (!allGranted) {
      addLog("❌ Permissions not granted. Camera & Microphone required.");
    } else {
      addLog("✅ Camera & Microphone permissions granted.");
    }

    return allGranted;
  }

  /// Initialize SDK

  Future<void> initSDK(String appKey) async {
    // Request permissions first
    bool granted = await requestPermissions();
    if (!granted) return;

    addLog("Initializing SDK with appKey: $appKey");
    ChatOptions options = ChatOptions(
      appKey: appKey,
      autoLogin: false,
      messagesReceiveCallbackIncludeSend: true,
      debugMode: true,
    );
    await ChatClient.getInstance.init(options);
    await signIn();

    await ChatClient.getInstance.startCallback();
    addLog("✅ SDK initialized successfully.");
  }


  Future<void> signIn() async {
    final prefs = await SharedPreferences.getInstance();
    final MyId = prefs.getString('MyId');

    // Await the token fetching process
    await getChatTokenController.getToken(); // <-- Add this line to await the function
    final token = getChatTokenController.chatToken.value;

    addLog("Attempting login...");
    addLog("MyId: $MyId");
    addLog("Token: $token");

    if (MyId == null || MyId.isEmpty || token.isEmpty) {
      addLog("❌ Please set up User ID and Token first.");
      return;
    }

    // ... rest of your signIn method
    try {
      if (await ChatClient.getInstance.isConnected()) {
        addLog("✅ User is already logged in as: $MyId");
        return;
      }

      await ChatClient.getInstance.loginWithToken(MyId, token);
      addChatListener();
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

  void sendMessage({
    required String message,
    required String receiverId,
    bool isGroupChat = false,
  }) async {
    addLog("Preparing to send message...");
    addLog("Recipient ID: $receiverId");
    addLog("Message content: $message");

    if (receiverId.isEmpty || message.isEmpty) {
      addLog("❌ Recipient ID or message content cannot be empty.");
      return;
    }

    try {
      var msg = ChatMessage.createTxtSendMessage(
        targetId: receiverId,
        content: message,
        chatType: isGroupChat ? ChatType.GroupChat : ChatType.Chat,
      );

      addLog("📤 Sending message to $receiverId...");
      await ChatClient.getInstance.chatManager.sendMessage(msg);
      addLog("✅ Message sent to $receiverId successfully.");

      // ✅ শুধু backend এ পাঠাও
      final msgController = Get.find<MessageController>();
      await msgController.sendMessage(message: message);

      // ❌ UI তে আর add কোরো না (ওটা onMessagesReceived থেকে আসবে)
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
  /// Handle received messages
  Future<void> onMessagesReceived(List<ChatMessage> sdkMessages) async {
    final msgController = Get.find<MessageController>();
    final prefs = await SharedPreferences.getInstance();
    final myId = prefs.getString('MyId') ?? "";

    // Ensure we have current friend
    if (myFriendsController.friends.isEmpty || index >= myFriendsController.friends.length) return;
    final friend = myFriendsController.friends[index];

    addLog("📥 Received ${sdkMessages.length} messages from SDK.");

    for (var msg in sdkMessages) {
      addLog("---- New Message ----");
      addLog("Message ID: ${msg.msgId}");
      addLog("From: ${msg.from}");
      addLog("To: ${msg.to}");
      addLog("Chat Type: ${msg.chatType}");
      addLog("Message Type: ${msg.body.type}");

      if (msg.body.type == MessageType.TXT) {
        final body = msg.body as ChatTextMessageBody;
        addLog("Message Content: ${body.content}");

        // ✅ Only process if this message is between me and current friend
        final isCurrentChat =
            (msg.from == friend.id && msg.to == myId) || // friend → me
                (msg.from == myId && msg.to == friend.id);   // me → friend

        if (isCurrentChat) {
          msgController.messages.add(
            MessageModel(
              id: msg.msgId,
              chatId: "${friend.id}_$myId",
              senderId: msg.from.toString(),
              receiverId: msg.to.toString(),
              message: body.content,
              type: 'text',
              createdAt: DateTime.now(),
            ),
          );

          // auto scroll to bottom
          Future.delayed(const Duration(milliseconds: 100), () {
            if (msgController.scrollController.hasClients) {
              msgController.scrollController.animateTo(
                msgController.scrollController.position.maxScrollExtent,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              );
            }
          });
        } else {
          addLog("⚠️ Ignored message (not for current chat).");
        }
      } else {
        addLog("⚠️ Non-text message received, type: ${msg.body.type}");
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