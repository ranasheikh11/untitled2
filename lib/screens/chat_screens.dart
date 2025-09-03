import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:untitled2/controller/chat_controller.dart';
import 'package:untitled2/controller/get_chat_token.dart';
import '../controller/call/call_controller.dart';
import '../controller/message_controller.dart';
import '../main.dart';
import 'call/call_screen.dart';

class ChatScreen extends StatefulWidget {
  final String userId;
  final String userName; // Added parameter for user name
  final String profileImageUrl; // Added parameter for profile image

  ChatScreen({required this.userId, required this.userName, this.profileImageUrl = ''});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final MessageController messageController = Get.find<MessageController>();
  final TextEditingController textController = TextEditingController();
  final ChatController controller = Get.put(ChatController());
  final CallController callController = Get.put(CallController());
  final GetChatTokenController getChatTokenController = Get.put(GetChatTokenController());


  @override
  void initState() {
    super.initState();
    initChat();
  }

  Future<String> generateChannelName() async {
    final pref = await SharedPreferences.getInstance();
    var myId = pref.getString('MyId') ?? '';
    List<String> ids = [myId, widget.userId];
    ids.sort();

    return ids.join("_");
  }



  void initChat() async {
    await controller.initSDK(AgoraChatConfig.appKey);
    await controller.signIn();
    controller.addChatListener();
    await messageController.initPrefs();
    if(kDebugMode){
      print('my id is ${messageController.myId}');
    }
    await messageController.fetchMessages(friendId: widget.userId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.blue[700]),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Row(
          children: [
            CircleAvatar(
              radius: 20,
              backgroundColor: Colors.grey[300],
              backgroundImage: widget.profileImageUrl.isNotEmpty
                  ? NetworkImage(widget.profileImageUrl)
                  : null,
              child: widget.profileImageUrl.isEmpty
                  ? Icon(Icons.person, color: Colors.blue[700])
                  : null,
            ),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.userName,
                  style: TextStyle(
                    color: Colors.blue[700],
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Obx(() {
                  return Text(
                    messageController.isOnline.value ? "Online" : "Offline",
                    style: TextStyle(
                      color: messageController.isOnline.value
                          ? Colors.green
                          : Colors.grey,
                      fontSize: 12,
                    ),
                  );
                }),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.video_call, color: Colors.blue[700], size: 28),
            onPressed: () async {
                final channelName = await generateChannelName();
                Get.to(() => VideoCallScreen(channelName: channelName));
            },
          ),

          IconButton(
            icon: Icon(Icons.call, color: Colors.blue[700], size: 26),
            onPressed: () {
              // Handle voice call
            },
          ),
          SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage("assets/chat_bg.png"), // Add a subtle background pattern
                  fit: BoxFit.cover,
                ),
              ),
              child: Obx(() {
                if (messageController.isLoading.value) {
                  return Center(child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.blue[700]!),
                  ));
                }
                if (messageController.messages.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.chat, size: 60, color: Colors.grey[300]),
                        SizedBox(height: 16),
                        Text(
                          "No messages yet",
                          style: TextStyle(color: Colors.grey[500]),
                        ),
                        Text(
                          "Send a message to start the conversation",
                          style: TextStyle(color: Colors.grey[400], fontSize: 12),
                        ),
                      ],
                    ),
                  );
                }

                final msgs = messageController.messages;

                return ListView.builder(
                  padding: EdgeInsets.all(12),
                  itemCount: msgs.length,
                  reverse: false,
                  controller: messageController.scrollController,
                  itemBuilder: (context, index) {
                    final msg = msgs[index];
                    final isMe = msg.senderId == messageController.myId;

                    return Row(
                      mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
                      children: [
                        if (!isMe)
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: Colors.grey[300],
                            backgroundImage: widget.profileImageUrl.isNotEmpty
                                ? NetworkImage(widget.profileImageUrl)
                                : null,
                            child: widget.profileImageUrl.isEmpty
                                ? Icon(Icons.person, size: 14, color: Colors.blue[700])
                                : null,
                          ),
                        if (!isMe) SizedBox(width: 8),
                        Flexible(
                          child: Container(
                            margin: EdgeInsets.symmetric(vertical: 4),
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isMe ? Colors.blue[700] : Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 2,
                                  offset: Offset(0, 1),
                                )
                              ],
                            ),
                            child: Text(
                              msg.message,
                              style: TextStyle(
                                color: isMe ? Colors.white : Colors.black87,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                        if (isMe) SizedBox(width: 8),
                        if (isMe)
                          CircleAvatar(
                            radius: 14,
                            backgroundColor: Colors.grey[300],
                            // You would replace this with the current user's profile image
                            child: Icon(Icons.person, size: 14, color: Colors.blue[700]),
                          ),
                      ],
                    );
                  },
                );
              }),
            ),
          ),
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Row(
                        children: [
                          SizedBox(width: 16),
                          Expanded(
                            child: TextField(
                              controller: textController,
                              decoration: InputDecoration(
                                hintText: "Type a message...",
                                border: InputBorder.none,
                                hintStyle: TextStyle(color: Colors.grey[500]),
                              ),
                            ),
                          ),
                          IconButton(
                            icon: Icon(Icons.emoji_emotions_outlined, color: Colors.blue[700]),
                            onPressed: () {},
                          ),
                          IconButton(
                            icon: Icon(Icons.attach_file, color: Colors.blue[700]),
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ),
                  ),
                  SizedBox(width: 8),
                  Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.blue[700],
                    ),
                    child: IconButton(
                      icon: Icon(Icons.send, color: Colors.white),
                      onPressed: () async {
                        final text = textController.text.trim();
                        if (text.isNotEmpty) {
                          controller.sendMessage(message: text, receiverId: widget.userId);
                          textController.clear();
                        }
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}