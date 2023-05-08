import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../HttpService.dart';

class AudioTextWidget extends StatefulWidget {
  final String text;
  final String audioUrl;

  const AudioTextWidget(
      {super.key, required this.text, required this.audioUrl});

  @override
  State<AudioTextWidget> createState() => _AudioTextWidgetState();
}

class _AudioTextWidgetState extends State<AudioTextWidget> {
  AudioPlayer audioPlayer = AudioPlayer();
  bool _showText = true;

  @override void initState() {
    super.initState();
    audioPlayer.onPlayerStateChanged.listen((PlayerState playerState) async {
      debugPrint('playerState: ${playerState}');
      if (playerState == PlayerState.completed) {
        setState(() {
          _showText = false;
        });
        // 发送新的请求
        debugPrint('发送新的请求：');
        HttpService.instance.getNextAudio();
      }
    });
  }

  void _playAudio(String audioUrl) async {
    debugPrint(audioUrl);
    await audioPlayer.stop();
    await audioPlayer.play(UrlSource(audioUrl));
    setState(() {
      _showText = true;
    });
  }

  @override
  void didUpdateWidget(AudioTextWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.audioUrl != widget.audioUrl && widget.audioUrl != null) {
      debugPrint('执行更新didUpdateWidget：');
      _playAudio(widget.audioUrl);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: _showText ? 1.0 : 0,
      child: Container(
        padding: const EdgeInsets.all(10.0),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(5.0),
        ),
        child: Text(
          widget.text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
          ),
          softWrap: true,
        )
      )
    );
  }

  @override
  void dispose() {
    audioPlayer.dispose();
    super.dispose();
  }
}
