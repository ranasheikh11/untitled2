import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:untitled2/screens/sign_up_screen.dart';

import '../controller/login controller.dart';
import 'all_user-Screen.dart';

class LoginScreen extends StatelessWidget {
  final LoginController controller = Get.put(LoginController());

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Login")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: emailController, decoration: InputDecoration(labelText: "Email")),
            TextField(controller: passwordController, decoration: InputDecoration(labelText: "Password"), obscureText: true),
            SizedBox(height: 20),
            Obx(() {
              if (controller.isLoading.value) {
                return CircularProgressIndicator();
              }
              return ElevatedButton(
                onPressed: () async {
                  final email = emailController.text.trim();
                  final password = passwordController.text;
                  if (email.isEmpty || password.isEmpty) {
                    Get.snackbar("Error", "Email and password cannot be empty");
                    return;
                  }
                  await controller.loginUser(email, password);
                  if (controller.loginResponse.value != null) {
                    Get.to(AllUsersScreen());
                  }
                },
                child: Text("Login"),
              );


            }),

            ElevatedButton(onPressed: (){
              Get.to(RegisterScreen());
            }, child: Text('Sign up')),
            Obx(() {
              if (controller.loginResponse.value != null) {
                return Text("Logged in as: ${controller.loginResponse.value!.user.name}");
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
