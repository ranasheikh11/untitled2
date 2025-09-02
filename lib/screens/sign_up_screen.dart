import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controller/signup_controller.dart';

class RegisterScreen extends StatelessWidget {
  final RegisterController controller = Get.put(RegisterController());

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Register')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Obx(() => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              decoration: InputDecoration(labelText: 'Name'),
              onChanged: (val) => controller.name.value = val,
            ),
            TextField(
              decoration: InputDecoration(labelText: 'Email'),
              onChanged: (val) => controller.email.value = val,
            ),
            TextField(
              decoration: InputDecoration(labelText: 'Password'),
              obscureText: true,
              onChanged: (val) => controller.password.value = val,
            ),
            SizedBox(height: 20),
            Text('Select District'),
            DropdownButton<String>(
              value: controller.selectedDistrict.value.isEmpty
                  ? null
                  : controller.selectedDistrict.value,
              hint: Text('Select district'),
              items: controller.districts.map((district) {
                return DropdownMenuItem(
                  value: district,
                  child: Text(district),
                );
              }).toList(),
              onChanged: (val) {
                if (val != null) controller.selectedDistrict.value = val;
              },
            ),
            SizedBox(height: 20),
            controller.isLoading.value
                ? Center(child: CircularProgressIndicator())
                : ElevatedButton(
              onPressed: controller.registerUser,
              child: Text('Register'),
            ),
            SizedBox(height: 20),
            if (controller.user.isNotEmpty) ...[
              Text('User ID: ${controller.user['id']}'),
              Text('Email: ${controller.user['email']}'),
              Text('Location: ${controller.user['location']['coordinates']}'),
            ]
          ],
        )),
      ),
    );
  }
}
