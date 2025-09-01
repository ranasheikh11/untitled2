import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled2/controller/all_user_controller.dart';
import 'package:untitled2/screens/all_user-Screen.dart';
import 'package:untitled2/screens/chat_screens.dart';
import 'package:untitled2/screens/login_screen.dart';

import 'get_friend_request_screen.dart';

class BottomNavController extends GetxController {
  var currentIndex = 0.obs;

  void changeIndex(int index) {
    currentIndex.value = index;
  }
}

class BottomNavScreen extends StatelessWidget {
  final BottomNavController controller = Get.put(BottomNavController());
  final AllUsersController allUsersController = Get.put(AllUsersController());

  List<Widget> get screens => [
        Center(child: AllUsersScreen()),
        Obx(() {
          if (allUsersController.usersList.isEmpty ||
              controller.currentIndex.value >= allUsersController.usersList.length) {
            return const Center(child: Text("No user selected"));
          }
          return Center(
            child: ChatScreen(
              userId: allUsersController.usersList[controller.currentIndex.value].id,
            ),
          );
        }),
        Center(child: GetFriendRequest()),
    Center(
      child: ElevatedButton(
        onPressed: () async {
          final prefs = await SharedPreferences.getInstance();
          await prefs.clear(); // Clear all saved data
          print("✅ Logged out: SharedPreferences cleared");

          // Navigate to login screen (replace with your login route)
          Get.to(LoginScreen());
        },
        child: const Text('Logout'),
      ),
    ),

  ];

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Scaffold(
        body: screens[controller.currentIndex.value],
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: controller.currentIndex.value,
          onTap: controller.changeIndex,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.blue,
          unselectedItemColor: Colors.grey,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.message),
              label: "Message",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.smart_toy), // AI chat icon
              label: "AI Chat",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.call),
              label: "Call",
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: "Profile",
            ),
          ],
        ),
      ),
    );
  }
}

