import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:untitled2/controller/chat_controller.dart';
import 'package:untitled2/controller/message_controller.dart';
import 'package:untitled2/screens/chat_screens.dart';

import '../controller/all_user_controller.dart';
import '../controller/my_friend_controller.dart';

class MyFriendsScreen extends StatelessWidget {
  final MyFriendsController controller = Get.put(MyFriendsController());
  final AllUsersController allUsersController = Get.put(AllUsersController());
  final MessageController messageController = Get.put(MessageController());


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Friends")),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.isNotEmpty) {
          return Center(
            child: Text(
              controller.errorMessage.value,
              style: const TextStyle(color: Colors.red),
            ),
          );
        }

        if (controller.friends.isEmpty) {
          return const Center(
            child: Text("No friends found."),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: controller.friends.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final user = allUsersController.usersList[index];
            final friend = controller.friends[index];

            return ListTile(
              trailing: IconButton(onPressed: () async {
                //final chat = messageController.messages[index]??'no message yet';
                await messageController.fetchMessages(chatId:friend.id);
                Get.to(ChatScreen(userId: user.id));
              }, icon: Icon(Icons.chat)),
              leading: CircleAvatar(
                radius: 26,
                backgroundImage: friend.profileImage != null
                    ? NetworkImage(friend.profileImage!)
                    : null,
                child: friend.profileImage == null
                    ? Text(friend.name[0].toUpperCase())
                    : null,
              ),
              title: Text(friend.name),
              subtitle: Text(friend.email),
            );
          },
        );
      }),
    );
  }
}
