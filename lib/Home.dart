import 'package:aidytool/WebPage.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'Browser.dart';
import 'CameraPage.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({Key? key, required this.title}) : super(key: key);

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final AudioPlayer _audioPlayer = AudioPlayer(); // 用于播放无声音乐

  // 该函数可用于后台运行某些任务，例如在音乐播放器应用中，即使用户切换到其他应用，仍然需要保持音乐的播放。因此，通过播放无声音频文件来保持应用的后台任务运行，从而达到不被系统关闭的效果。
  void _startBackgroundTask() async {
    // 定义无声音频文件的 URL
    String silentAudioUrl = 'audio/silence.m4a';
    // 播放无声音频文件
    await _audioPlayer.play(AssetSource(silentAudioUrl));
    // 监听播放器状态改变
    _audioPlayer.onPlayerStateChanged.listen((PlayerState playerState) async {
      // 如果播放器状态为已完成
      if (playerState == PlayerState.completed) {
        // 停止播放器
        await _audioPlayer.stop();
        // 重新播放无声音频文件
        await _audioPlayer.play(AssetSource(silentAudioUrl));
      }
    });
  }

  @override
  void initState() {
    super.initState();
    _startBackgroundTask();
    printLog();
  }

  Future<void> printLog() async {
    while (true) {
      print("运行中...");
      await Future.delayed(const Duration(seconds: 5));
    }
  }

  @override
  Widget build(BuildContext context) {
    // SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Color(0xff62BCF7),
    ));
    return const Scaffold(
      // extendBodyBehindAppBar: true,
      body: SafeArea(
        // child: WebPage(url: 'http://124.223.181.243:3000/'),
        // child: WebPage(url: 'http://192.168.7.112:3000/'),
        child: CameraPage(cameras: []),
      ),
    );
  }
}
