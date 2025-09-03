import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class GetFriendRequestController extends GetxController {
  var isLoading = false.obs;
  var requests = <FriendRequest>[].obs;
  var errorMessage = ''.obs;


  @override
  void onInit() {
    super.onInit();
    fetchFriendRequests();
  }

  // Fetch all friend requests
  Future<void> fetchFriendRequests() async {
    isLoading.value = true;
    errorMessage.value = '';
    requests.clear();

    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken') ?? '';

    final url = Uri.parse("https://finalbackend-production-c316.up.railway.app/api/friend/get-friend-requests");

    try {

      final response = await http.get(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
      );


      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final list = data['requests'] as List<dynamic>;

        requests.value = list.map((json) => FriendRequest.fromJson(json)).toList();
      } else if (response.statusCode == 401) {
        errorMessage.value = "Unauthorized. Please login again.";
      } else {
        errorMessage.value = "Error: ${response.statusCode}";
      }
    } catch (e) {
      errorMessage.value = "Exception: $e";
    } finally {
      isLoading.value = false;
    }
  }

  // Accept a friend request
  Future<void> acceptFriendRequest(String requestId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken') ?? '';

    final url = Uri.parse("https://finalbackend-production-c316.up.railway.app/api/friend/accept-request");

    try {
      print("➡ Attempting to accept friend request: $requestId");
      print("➡ Using token: $token");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({"requestId": requestId}),
      );

      print("⬅ Response status: ${response.statusCode}");
      print("⬅ Response body: ${response.body}");

      if (response.statusCode == 200) {
        // Update local list
        int index = requests.indexWhere((r) => r.id == requestId);
        if (index != -1) {
          requests[index].status = "accepted";
          requests.refresh();
          print("✅ Friend request accepted locally: ${requests[index].sender.name}");
        } else {
          print("⚠ Warning: Request not found in local list");
        }
      } else if (response.statusCode == 401) {
        print("❌ Unauthorized: Token may be invalid or expired");
      } else {
        print("❌ Error accepting friend request: ${response.statusCode}");
      }
    } catch (e) {
      print("⚠ Exception while accepting friend request: $e");
    } finally {
      print("⏹ Accept request finished for requestId: $requestId");
    }
  }

  Future<void> deleteFriendRequest(String requestId) async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('jwtToken') ?? '';

    final url = Uri.parse("https://finalbackend-production-c316.up.railway.app/api/friend/delete-request/$requestId");

    try {
      print("➡ Deleting friend request with ID: $requestId, token: $token");

      final response = await http.delete(
        url,
        headers: {
          "Content-Type": "application/json",
          "Authorization": "Bearer $token",
        },
        body: jsonEncode({"requestId": requestId}),
      );

      print("⬅ Response status: ${response.statusCode}");
      print("⬅ Response body: ${response.body}");

      if (response.statusCode == 200) {

      } else {
        final data = jsonDecode(response.body);
      }
    } catch (e) {
      print("⚠ Exception deleting friend request: $e");
    } finally {
      print("⏹ Delete request finished for ID: $requestId");
    }
  }

}





// Model classes
class FriendRequest {
  final String id;
  String status; // mutable to update
  final DateTime createdAt;
  final Sender sender;

  FriendRequest({
    required this.id,
    required this.status,
    required this.createdAt,
    required this.sender,
  });

  factory FriendRequest.fromJson(Map<String, dynamic> json) {
    return FriendRequest(
      id: json['_id'],
      status: json['status'] ?? 'pending',
      createdAt: DateTime.parse(json['createdAt']),
      sender: Sender.fromJson(json['senderId']),
    );
  }
}

class Sender {
  final String id;
  final String name;
  final String email;

  Sender({required this.id, required this.name, required this.email});

  factory Sender.fromJson(Map<String, dynamic> json) {
    return Sender(
      id: json['_id'],
      name: json['name'] ?? '',
      email: json['email'] ?? '',
    );
  }
}
