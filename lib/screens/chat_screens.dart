import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:untitled2/controller/all_user_controller.dart';
import 'package:untitled2/controller/chat_controller.dart';

import '../main.dart';

class ChatScreen extends StatelessWidget {
  final String userId;

  ChatScreen({super.key, required this.userId});

  final ChatController controller = Get.put(ChatController());

  @override
  Widget build(BuildContext context) {
    var index = 0;
    var appKey = AgoraChatConfig.appKey;

    controller.initSDK(appKey);
    controller.addChatListener();
    controller.signIn();

    final AllUsersController allUsersController = Get.put(AllUsersController());

    // ---- Dummy messages add ----
    if (controller.messages.isEmpty) {
      controller.messages.addAll([
        {"sender": "other", "content": "Hi Rana 👋"},
        {"sender": "me", "content": "Hello! How are you?"},
        {"sender": "other", "content": "I'm good, thanks!"},
      ]);
    }

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.teal,
        titleSpacing: 0,
        title: Row(
          children: [
            const CircleAvatar(
              backgroundImage: NetworkImage(
                "https://i.pravatar.cc/150?img=3",
              ),
              radius: 20,
            ),
            const SizedBox(width: 10),
            Text(
              "User Name",
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.call),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.videocam),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // Chat Messages
          Expanded(
            child: Obx(() => ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: controller.messages.length,
              itemBuilder: (_, index) {
                final msg = controller.messages[index];
                final isMe = msg["sender"] == "me";
                return Align(
                  alignment:
                  isMe ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isMe ? Colors.teal : Colors.grey.shade300,
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft:
                        isMe ? const Radius.circular(16) : Radius.zero,
                        bottomRight:
                        isMe ? Radius.zero : const Radius.circular(16),
                      ),
                    ),
                    child: Text(
                      msg["content"] ?? "",
                      style: TextStyle(
                        color: isMe ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                );
              },
            )),
          ),

          // Bottom input field
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller.messageController,
                      decoration: InputDecoration(
                        hintText: "Type a message...",
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: Colors.teal,
                    radius: 24,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: () {
                        final text =
                        controller.messageController.text.trim();
                        if (text.isNotEmpty) {
                          controller.messages
                              .add({"sender": "me", "content": text});
                          controller.messageController.clear();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
