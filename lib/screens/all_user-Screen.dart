import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/all_user_controller.dart';
import '../controller/send_friend_request.dart';
import 'chat_screens.dart';

class AllUsersScreen extends StatelessWidget {
  final AllUsersController controller = Get.put(AllUsersController());
  final FriendRequestController friendRequestController = Get.put(FriendRequestController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text("All Users"),
        elevation: 0,
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Text(
              controller.errorMessage.value,
              style: const TextStyle(color: Colors.red, fontSize: 16),
            ),
          );
        }

        if (controller.usersList.isEmpty) {
          return const Center(
            child: Text(
              "No users found.",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: controller.usersList.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final user = controller.usersList[index];
            return GestureDetector(
              onTap: () {
                Get.to(ChatScreen(userId: user.id, userName: user.name,));
              },
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: ListTile(
                  contentPadding:
                  const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  leading: CircleAvatar(
                    radius: 26,
                    backgroundColor: Colors.blue.shade100,
                    child: Text(
                      user.name.isNotEmpty ? user.name[0].toUpperCase() : "?",
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(
                    user.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 16),
                  ),
                  subtitle: Text(
                    user.email,
                    style: const TextStyle(color: Colors.grey, fontSize: 14),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        onPressed: () {
                          friendRequestController.sendFriendRequest(user.id);
                        },
                        icon: const Icon(Icons.person_add, color: Colors.green),
                      ),
                      // IconButton(
                      //   onPressed: () {
                      //     Get.to(ChatScreen(userId: user.id));
                      //   },
                      //   icon: const Icon(Icons.message, color: Colors.blue),
                      // ),
                    ],
                  ),

                ),
              ),
            );
          },
        );
      }),
    );
  }
}
