import 'package:get/get.dart';
import 'package:logger/logger.dart';
import 'package:agora_rtc_engine/agora_rtc_engine.dart';
import 'package:untitled2/controller/service/token_service.dart';

class CallController extends GetxController {
  late RtcEngine engine;
  var inCall = false.obs;
  var channelName = "".obs;
  var isMicMuted = false.obs;
  var isVideoMuted = false.obs;
  var remoteUid = 0.obs;

  final Logger _logger = Logger();
  final TokenController tokenController = Get.put(TokenController());

  @override
  void onInit() {
    super.onInit();
    _initializeAgora();
  }

  Future<void> _initializeAgora() async {
    try {
      engine = createAgoraRtcEngine();
      await engine.initialize(RtcEngineContext(appId: "90ccc2451c1141ef92468018663b9a3b"));

      _logger.i("Agora engine initialized");

      engine.registerEventHandler(
        RtcEngineEventHandler(
          onJoinChannelSuccess: (connection, elapsed) {
            _logger.i("Local user joined channel: ${connection.channelId}");
            inCall.value = true;
          },
          onUserJoined: (connection, uid, elapsed) {
            _logger.i("Remote user joined: $uid");
            remoteUid.value = uid;
          },
          onUserOffline: (connection, uid, reason) {
            _logger.i("Remote user offline: $uid, reason: $reason");
            remoteUid.value = 0;
          },
          onError: (err, msg) {
            _logger.e("Agora error: $err, $msg");
            Get.snackbar("Error", "Call error: $msg");
          },
        ),
      );

    } catch (e, s) {
      _logger.e("Error initializing Agora: $e", error: e, stackTrace: s);
    }
  }

  Future<void> initCall(String channel, {bool isVideoCall = true}) async {
    channelName.value = channel;

    final String rtcToken = await tokenController.getRtcToken(
      channelName: channel,
      uid: 0,
    );

    if (rtcToken.isEmpty) return;

    if (isVideoCall) {
      await engine.enableVideo();
      await engine.startPreview();
      _logger.i("Video enabled and preview started");
    }

    await engine.joinChannel(
      token: rtcToken,
      channelId: channel,
      uid: 0,
      options: const ChannelMediaOptions(
        clientRoleType: ClientRoleType.clientRoleBroadcaster,
        autoSubscribeAudio: true,
        autoSubscribeVideo: true,
      ),
    );

    _logger.i("Joined channel: $channel");
  }


  Future<void> toggleMic() async {
    try {
      isMicMuted.value = !isMicMuted.value;
      await engine.muteLocalAudioStream(isMicMuted.value);
      _logger.i("Microphone ${isMicMuted.value ? 'muted' : 'unmuted'}");
    } catch (e, s) {
      _logger.e("Error toggling mic: $e", error: e, stackTrace: s);
    }
  }

  Future<void> toggleVideo() async {
    try {
      isVideoMuted.value = !isVideoMuted.value;
      await engine.muteLocalVideoStream(isVideoMuted.value);
      _logger.i("Video ${isVideoMuted.value ? 'muted' : 'unmuted'}");
    } catch (e, s) {
      _logger.e("Error toggling video: $e", error: e, stackTrace: s);
    }
  }

  Future<void> switchCamera() async {
    try {
      await engine.switchCamera();
      _logger.i("Camera switched");
    } catch (e, s) {
      _logger.e("Error switching camera: $e", error: e, stackTrace: s);
    }
  }

  Future<void> leaveCall() async {
    try {
      await engine.leaveChannel();
      inCall.value = false;
      remoteUid.value = 0;
      _logger.i("Left channel: ${channelName.value}");
    } catch (e, s) {
      _logger.e("Error leaving call: $e", error: e, stackTrace: s);
    }
  }

  @override
  void onClose() {
    engine.release();
    _logger.i("Agora engine released");
    super.onClose();
  }
}