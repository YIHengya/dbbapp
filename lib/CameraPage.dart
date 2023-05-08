import 'dart:async';
import 'dart:ui';
import 'dart:isolate';
import 'package:aidytool/Widget/AudioTextWidget.dart';
import 'package:aidytool/DataManager.dart';
import 'package:aidytool/EventData.dart';
import 'package:aidytool/Widget/VideoWidget.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'dart:ui';
import 'package:video_player/video_player.dart';
import 'DraggableImages.dart';
import 'EventBus.dart';

class CameraPage extends StatefulWidget {
  final List<CameraDescription>? cameras;
  const CameraPage({Key? key, required this.cameras}) : super(key: key);

  @override
  State<CameraPage> createState() => CameraPageState();
}

class CameraPageState extends State<CameraPage> {
  late CameraController _cameraController;
  VideoPlayerController? _videoController;
  dynamic _audioData = DataManager.instance.audioData;
  dynamic _pics = DataManager.instance.pics;
  late StreamSubscription _myEventSubscription;
  bool _isVideoVisible = true;

  @override
  void initState() {
    super.initState();
    initCamera(widget.cameras![0]);
    initVideoPlayer();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: []);
    _myEventSubscription = eventBus.on<EventData>((event) {
      if(event.type == EventType.SETPIC) {
        setState(() {
          _pics = DataManager.instance.pics;
        });
      } else if (event.type == EventType.PLAYAUDIO) {
        setState(() {
          _audioData = DataManager.instance.audioData;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    debugPrint("[build]CameraPageState");
    String audioUrl = _audioData['audioUrl'] ?? 'none';
    String subTitle = _audioData['subTitle'] ?? 'none';
    return GestureDetector(
      onTap: () {
        showDialog(
            context: context,
            builder: (BuildContext context) {
              return buildAlertDialog();
            });
      },
      child: Scaffold(
          body: Center(
              child: Stack(children: [
                buildCameraPreview(_cameraController),
                Positioned(
                  left: 20, right: 20, bottom: 20,
                  child: AudioTextWidget(
                    text: subTitle,
                    audioUrl: audioUrl,
                  ),
                ),
                if (imageUrls().isNotEmpty) DraggableImages(imageUrls: imageUrls()),
                if (videoPlayerUrl() != null)
                  Positioned(
                    top: 400,
                      child: _isVideoVisible ? VideoWidget(url: videoPlayerUrl()!, onRemove: () {
                        setState(() {
                          _isVideoVisible = false;
                        });
                      }) : Container()
                  )
              ])
          )
      ),
    );
  }

  Future<void> initCamera(CameraDescription cameraDescription) async {
    _cameraController =
        CameraController(cameraDescription, ResolutionPreset.high);
    try {
      await _cameraController.initialize();
      setState(() {});
    } on CameraException catch (e) {
      debugPrint("camera error $e");
    }
  }

  initVideoPlayer() {
    String? videoUrl = videoPlayerUrl();
    if (videoUrl == null) {
      _videoController = null;
      return;
    }
    _videoController = VideoPlayerController.network(videoUrl);
    try {
      _videoController?.initialize();
      setState(() {});
      _videoController?.play();
    } catch (e) {
      debugPrint("video player error $e");
    }
  }


  String? videoPlayerUrl() {
    String? url = _audioData['attachment']?['welcomeVideo'];
    return url;
  }

  // 屏幕上需要显示的图片 images : set_pic + welcomeGif 
  List<String> imageUrls() {
    String? gif = _audioData['attachment']?['welcomeGif'];
    List<String> a = _pics.map<String>((dynamic item) => item.toString()).toList();
    List<String> combinedList = [];
    if (gif != null) {
      combinedList.add(gif);
    }
    combinedList.addAll(a);
    return combinedList;
  }

  Widget buildCameraPreview(controller) {
    final physicalSize = window.physicalSize;
    final deviceRatio = physicalSize.width / physicalSize.height;
    return AspectRatio(
      aspectRatio: deviceRatio,
      child: CameraPreview(controller),
    );
  }

  Widget buildAlertDialog() {
    return AlertDialog(
      title: const Text('提示'),
      content: const Text('退出该直播页面？'),
      actions: <Widget>[
        TextButton(
          child: const Text('取消'),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        TextButton(
          child: const Text('确定'),
          onPressed: () {
            debugPrint('Isolate thread: ${Isolate.current.debugName}');
            Navigator.of(context).pop();
            Navigator.of(context).pop();
          },
        ),
      ],
    );
  }

  Widget _buildVideoPlayer() {
    return SizedBox(
      width: 300,
      height: 200,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          if (_videoController != null)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Expanded(child: VideoPlayer(_videoController!))
              ],
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _videoController?.pause();
    _videoController?.dispose();
    _cameraController.dispose();
    _myEventSubscription.cancel();
    super.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: [SystemUiOverlay.top]);
  }
}
