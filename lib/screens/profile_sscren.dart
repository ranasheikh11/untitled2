import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:untitled2/controller/chat_controller.dart';
import 'package:untitled2/controller/find_friend_controller.dart';
import 'package:untitled2/screens/find_friend/find_friend_screen.dart';
import 'package:untitled2/screens/login_screen.dart';

import '../controller/update_profile_controller.dart';

class ProfileScreen extends StatelessWidget {
  final ProfileController controller = Get.put(ProfileController());
  final FindFriendController findFriendController = Get.put(FindFriendController());
  final ChatController chatController = Get.put(ChatController());
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Profile")),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              CircleAvatar(
                radius: 50,
                backgroundImage: controller.profileImageUrl.value.isNotEmpty
                    ? NetworkImage(controller.profileImageUrl.value)
                    : null,
                child: controller.profileImageUrl.value.isEmpty
                    ? const Icon(Icons.person, size: 50)
                    : null,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: TextEditingController(text: controller.name.value),
                decoration: const InputDecoration(labelText: "Name"),
                onChanged: (val) => controller.name.value = val,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () async {
                  final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
                  if (picked != null) {
                    final file = File(picked.path);
                    controller.updateProfile(newName: controller.name.value, newImage: file);
                  }
                },
                child: const Text("Update Profile Image"),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  controller.updateProfile(newName: controller.name.value);
                },
                child: const Text("Update Name"),
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () {
                  controller.logout();
                  chatController.signOut();
                  Get.offAll(() =>  LoginScreen());
                },
                child: const Text("Logout"),
              ),ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () {
                  findFriendController.fetchNearbyFriends();
                  Get.to(FindFriendScreen());
                },
                child: const Text("find friend"),
              ),
            ],
          ),
        );
      }),
    );
  }
}
