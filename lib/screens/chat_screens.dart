import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:untitled2/controller/all_user_controller.dart';
import 'package:untitled2/controller/chat_controller.dart';

import '../main.dart';

class ChatScreen extends StatelessWidget {
  final String userId;


  ChatScreen({
    super.key,
    required this.userId,
  });

  final ChatController controller = Get.put(ChatController());
  @override
  Widget build(BuildContext context) {
    var index = 0;
    var appKey = AgoraChatConfig.appKey;
    // Init SDK and listener once
    controller.initSDK(appKey);
    controller.addChatListener();

    final AllUsersController allUsersController = Get.put(AllUsersController());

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
                    onPressed: () => controller.signIn(),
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
                    onPressed: () => controller.sendMessage(id:allUsersController.usersList[index].id,isGroupChat: false,),
                    child: const Text("SEND SINGLE CHAT"),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => controller.sendMessage(id:allUsersController.usersList[index].id,isGroupChat: true),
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
