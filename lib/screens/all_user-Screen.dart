import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/all_user_controller.dart';
import 'chat_screens.dart';

class AllUsersScreen extends StatelessWidget {
  final AllUsersController controller = Get.put(AllUsersController());

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(title: Text("All Users")),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        if (controller.errorMessage.value.isNotEmpty) {
          return Center(
            child: Text(
              controller.errorMessage.value,
              style: TextStyle(color: Colors.red),
            ),
          );
        }

        if (controller.usersList.isEmpty) {
          return Center(child: Text("No users found."));
        }

        return ListView.builder(
          itemCount: controller.usersList.length,
          itemBuilder: (context, index) {
            final user = controller.usersList[index];
            return ListTile(
              onTap: (){
                Get.to(ChatScreen(userId: user.id));
              },
              title: Text(user.name),
              subtitle: Text(user.email),
              trailing: Text(
                "${user.createdAt.day}/${user.createdAt.month}/${user.createdAt.year}",
                style: TextStyle(fontSize: 12),
              ),
            );
          },
        );
      }),
    );
  }
}
