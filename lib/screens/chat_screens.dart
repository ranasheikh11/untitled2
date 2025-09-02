import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:untitled2/controller/all_user_controller.dart';
import 'package:untitled2/controller/chat_controller.dart';

import '../controller/message_controller.dart';
import '../main.dart';

class ChatScreen extends StatefulWidget {
  final String userId;
  ChatScreen({required this.userId});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final MessageController messageController = Get.find<MessageController>();
  final TextEditingController textController = TextEditingController();
  final ChatController controller = Get.put(ChatController());

  @override
  void initState() {
    super.initState();
    initChat();
  }

  void initChat() async {
    await controller.initSDK(AgoraChatConfig.appKey);
    await controller.signIn();// wait for SDK ready
    await messageController.initPrefs();
    await messageController.fetchMessages(ChatId: widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Chat")),
      body: Column(
        children: [
          Expanded(
            child: Obx(() {
              if (messageController.isLoading.value) return Center(child: CircularProgressIndicator());
              if (messageController.messages.isEmpty) return Center(child: Text("No messages yet."));

              final msgs = messageController.messages.reversed.toList(); // newest at bottom
              return ListView.builder(
                padding: EdgeInsets.all(12),
                itemCount: msgs.length,
                itemBuilder: (context, index) {
                  final msg = msgs[index];
                  final isMe = msg.senderId == messageController.myId;
                  return Align(
                    alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: EdgeInsets.symmetric(vertical: 4),
                      padding: EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: isMe ? Colors.teal : Colors.grey[300],
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                          bottomLeft: isMe ? Radius.circular(16) : Radius.zero,
                          bottomRight: isMe ? Radius.zero : Radius.circular(16),
                        ),
                      ),
                      child: Text(msg.message, style: TextStyle(color: isMe ? Colors.white : Colors.black87)),
                    ),
                  );
                },
              );
            }),
          ),
          SafeArea(
            child: Row(
              children: [
                Expanded(
                  child: TextField(controller: textController, decoration: InputDecoration(hintText: "Type...")),
                ),
                IconButton(
                  icon: Icon(Icons.send),
                  onPressed: () async {

                    final text = textController.text.trim();
                    if (text.isNotEmpty) {
                      controller.sendMessage(id: widget.userId,message: text);
                      await messageController.sendMessage(receiverId: widget.userId, message: text);
                      textController.clear();
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

