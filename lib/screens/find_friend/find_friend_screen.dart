import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controller/find_friend_controller.dart';

class FindFriendScreen extends StatelessWidget {
  final FindFriendController controller = Get.put(FindFriendController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Find Friends")),
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }

        if (controller.nearbyUsers.isEmpty) {
          return Center(child: Text("No friends found nearby."));
        }

        return ListView.builder(
          itemCount: controller.nearbyUsers.length,
          itemBuilder: (context, index) {
            final user = controller.nearbyUsers[index];
            return ListTile(
              leading: CircleAvatar(child: Text(user.name[0])),
              title: Text(user.name),
              subtitle: Text(user.email ?? ""),
            );
          },
        );
      }),
      floatingActionButton: FloatingActionButton(
        onPressed: controller.fetchNearbyFriends,
        child: Icon(Icons.location_searching),
      ),
    );
  }
}
