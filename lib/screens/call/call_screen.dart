import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import '../../controller/call/call_controller.dart';

class VideoCallScreen extends StatefulWidget {
  final String channelName;
  const VideoCallScreen({super.key, required this.channelName});

  @override
  State<VideoCallScreen> createState() => _VideoCallScreenState();
}

class _VideoCallScreenState extends State<VideoCallScreen> {
  final CallController callController = Get.put(CallController());

  @override
  void initState() {
    super.initState();
    callController.initCall(widget.channelName, isVideoCall: true);
  }

  @override
  void dispose() {
    callController.leaveCall();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Obx(() {
        if (!callController.inCall.value) {
          return const Center(child: CircularProgressIndicator());
        }

        return Stack(
          children: [
            /// Remote video view
            callController.remoteUid.value != 0
                ? Positioned.fill(
              child: AgoraVideoView(
                controller: VideoViewController.remote(
                  rtcEngine: callController.engine,
                  canvas: VideoCanvas(uid: callController.remoteUid.value),
                  connection: RtcConnection(channelId: widget.channelName),
                ),
              ),
            )
                : const Center(child: Text("Waiting for remote user...", style: TextStyle(color: Colors.white))),

            Positioned(
              top: 40,
              right: 20,
              width: 120,
              height: 160,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: AgoraVideoView(
                  controller: VideoViewController(
                    rtcEngine: callController.engine,
                    canvas: const VideoCanvas(uid: 0),
                  ),
                ),
              ),
            ),

            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 30),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white24,
                      child: IconButton(
                        icon: Icon(
                          callController.isMicMuted.value ? Icons.mic_off : Icons.mic,
                          color: Colors.white,
                        ),
                        onPressed: () async {
                          await callController.toggleMic();
                        },
                      ),
                    ),

                    CircleAvatar(
                      radius: 32,
                      backgroundColor: Colors.red,
                      child: IconButton(
                        icon: const Icon(Icons.call_end, color: Colors.white),
                        onPressed: () async {
                          await callController.leaveCall();
                          Get.back();
                        },
                      ),
                    ),

                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white24,
                      child: IconButton(
                        icon: const Icon(Icons.switch_camera, color: Colors.white),
                        onPressed: () async {
                          await callController.switchCamera();
                        },
                      ),
                    ),

                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Colors.white24,
                      child: IconButton(
                        icon: Icon(
                          callController.isVideoMuted.value ? Icons.videocam_off : Icons.videocam,
                          color: Colors.white,
                        ),
                        onPressed: () async {
                          await callController.toggleVideo();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}