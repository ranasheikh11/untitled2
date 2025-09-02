import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/get_friend_request_controller.dart';
import 'chat_screens.dart';

class GetFriendRequest extends StatelessWidget {
  final GetFriendRequestController controller = Get.put(
    GetFriendRequestController(),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Friend Requests"),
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

        if (controller.requests.isEmpty) {
          return const Center(
            child: Text(
              "No friend requests.",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: controller.requests.length,
          separatorBuilder: (_, __) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final req = controller.requests[index];
            return Card(
              elevation: 3,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  vertical: 12,
                  horizontal: 16,
                ),
                leading: CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.blue.shade100,
                  child: Text(
                    req.sender.name.isNotEmpty
                        ? req.sender.name[0].toUpperCase()
                        : "?",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                title: Text(
                  req.sender.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                subtitle: ElevatedButton(onPressed: (){
                  controller.deleteFriendRequest(controller.requests[index].id);
                }, child: Text('delete')),
                trailing: GestureDetector(
                  onTap: () {
                    controller.acceptFriendRequest(
                      controller.requests[index].id,
                    );
                  },
                  child: Text(
                    req.status,
                    style: TextStyle(
                      fontSize: 14,
                      color: req.status == "accept"
                          ? Colors.orange
                          : Colors.green,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                onTap: () {
                  // Open chat with sender
                  Get.to(ChatScreen(userId: req.sender.id));
                },
              ),
            );
          },
        );
      }),
    );
  }
}
