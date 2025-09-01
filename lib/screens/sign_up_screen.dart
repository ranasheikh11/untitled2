import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:untitled2/screens/login_screen.dart';

import '../controller/signup_controller.dart';


class RegisterScreen extends StatelessWidget {
  final RegisterController controller = Get.put(RegisterController());

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Register")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: nameController, decoration: InputDecoration(labelText: "Name")),
            TextField(controller: emailController, decoration: InputDecoration(labelText: "Email")),
            TextField(controller: passwordController, decoration: InputDecoration(labelText: "Password"), obscureText: true),
            SizedBox(height: 20),
            Obx(() {
              if (controller.isLoading.value) {
                return CircularProgressIndicator();
              }
              return ElevatedButton(
                onPressed: () {
                  controller.registerUser(
                    nameController.text,
                    emailController.text,
                    passwordController.text,
                  );
                  Get.to(LoginScreen());
                },
                child: Text("Register"),
              );
            }),
            Obx(() {
              if (controller.registerResponse.value != null) {
                return Text("Registered: ${controller.registerResponse.value!.user.name}");
              } else if (controller.errorMessage.value.isNotEmpty) {
                return Text(controller.errorMessage.value, style: TextStyle(color: Colors.red));
              }
              return SizedBox.shrink();
            })
          ],
        ),
      ),
    );
  }
}
