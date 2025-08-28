import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:untitled2/controller/chat_controller.dart';

class ChatScreen extends StatelessWidget {
  final String appKey;
  final String userId;
  final String token;

  ChatScreen({
    super.key,
    required this.appKey,
    required this.userId,
    required this.token,
  });

  final ChatController controller = Get.put(ChatController());
  @override
  Widget build(BuildContext context) {
    // Init SDK and listener once
    controller.initSDK(appKey);
    controller.addChatListener();

    return Scaffold(
      appBar: AppBar(title: const Text("Agora Chat")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => controller.signIn(userId, token),
                    child: const Text("SIGN IN"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => controller.signOut(),
                    child: const Text("SIGN OUT"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller.chatIdController,
              decoration: const InputDecoration(
                hintText: "Recipient User ID",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: controller.messageController,
              decoration: const InputDecoration(
                hintText: "Message",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => controller.sendMessage(isGroupChat: false),
                    child: const Text("SEND SINGLE CHAT"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => controller.sendMessage(isGroupChat: true),
                    child: const Text("SEND GROUP CHAT"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text("Chat Log:", style: TextStyle(fontWeight: FontWeight.bold)),
            const Divider(),
            Expanded(
              child: Obx(() => ListView.builder(
                itemCount: controller.logText.length,
                itemBuilder: (_, index) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Text(controller.logText[index]),
                ),
              )),
            ),
          ],
        ),
      ),
    );
  }
}
