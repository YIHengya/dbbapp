import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:video_player/video_player.dart';
import 'CameraPage.dart'; // 替换为包含CameraPage类的文件的路径
import 'Widget/VideoWidget.dart';

class GameMode extends StatelessWidget {
  final CameraDescription camera;

  const GameMode({Key? key, required this.camera}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GamePage(camera: camera),
    );
  }
}

class GamePage extends StatefulWidget {
  final CameraDescription camera;

  const GamePage({Key? key, required this.camera}) : super(key: key);

  @override
  _GamePageState createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> {
  late final TransformationController _transformationController;

  @override
  void initState() {
    super.initState();
    _transformationController = TransformationController();
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CameraPage(cameras: [widget.camera]),
        Positioned(
          top: 0,
          bottom: 0,
          left: 0,
          right: 0,
          child: InteractiveViewer(
            transformationController: _transformationController,
            boundaryMargin: EdgeInsets.all(double.infinity),
            minScale: 0.3,
            maxScale: 4,
            child: ConstrainedBox(
              
              constraints: BoxConstraints(
                maxHeight: double
                    .infinity, // Use double.infinity to fill the available height
                maxWidth: double.infinity,
              ),
              child: VideoWidget(
                url: 'https://cdn.guiji.ai/ows/media/xiaoboxiu1.b7f1a3ed.mp4',
                onRemove: () {
                  print('视频播放结束或出错');
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}
