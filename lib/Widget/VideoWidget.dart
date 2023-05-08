import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class VideoWidget extends StatefulWidget {
  final String url;
  final VoidCallback onRemove;
  const VideoWidget({super.key, required this.url, required this.onRemove});
  @override
  State<VideoWidget> createState() => _VideoWidgetState();
}

class _VideoWidgetState extends State<VideoWidget> {
  late VideoPlayerController _videoController;
  late Future<void> _initializeVideoPlayerFuture;

  @override
  void initState() {
    super.initState();
    _playVideo();
  }

  void _playVideo() {
    _videoController = VideoPlayerController.network(widget.url)
      ..initialize().then((_) {
        setState(() {
          _videoController.play();
        });
      });
    _videoController.addListener(() {
      final isVideoEnded = (_videoController.value.position ==
          _videoController.value.duration) &&
          _videoController.value.position != Duration.zero;
      final isVideoError = _videoController.value.hasError;
      if ((isVideoEnded || isVideoError)) {
        widget.onRemove();
      }
    });
  }

  @override
  void didUpdateWidget(VideoWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url != widget.url && widget.url != null) {
      debugPrint('执行更新didUpdateWidget：');

      _videoController.pause();
      _videoController.dispose();
      _playVideo();
    }
    super.didUpdateWidget(oldWidget);
  }

  @override
  void dispose() {
    _videoController.dispose();
    super.dispose();
  }

  // void _playVideo(String url) {
  //   if (_videoController != null) {
  //     _videoController.dispose();
  //   }
  //   _videoController = VideoPlayerController.network(url);
  //   _videoController.addListener(() {
  //     final isVideoEnded = (_videoController.value.position == _videoController.value.duration) &&
  //         _videoController.value.position != Duration.zero;
  //     final isVideoError = _videoController.value.hasError;
  //     if ((isVideoEnded || isVideoError) ) {
  //       widget.onRemove();
  //     }
  //   });
  //   try {
  //     _initializeVideoPlayerFuture = _videoController.initialize();
  //     _videoController.play();
  //   } catch (e) {
  //     debugPrint("video player error $e");
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      height: 200,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          _videoController.value.isInitialized
          ? AspectRatio(
            aspectRatio: _videoController.value.aspectRatio,
            child: VideoPlayer(_videoController),
          ): CircularProgressIndicator(),
        ],
      ),
    );
  }


}
