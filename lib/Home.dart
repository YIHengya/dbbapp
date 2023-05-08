import 'package:aidytool/WebPage.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'Browser.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({Key? key, required this.title}) : super(key: key);

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final AudioPlayer _audioPlayer = AudioPlayer(); // 用于播放无声音乐
  void _startBackgroundTask() async {
    // 无声音频文件的 URL
    String silentAudioUrl = 'audio/silence.m4a';
    await _audioPlayer.play(AssetSource(silentAudioUrl));
    _audioPlayer.onPlayerStateChanged.listen((PlayerState playerState) async {
      if (playerState == PlayerState.completed) {
        await _audioPlayer.stop();
        await _audioPlayer.play(AssetSource(silentAudioUrl));
      }
    });
  }

  @override void initState() {
    super.initState();
    _startBackgroundTask();
    printLog();
  }

  Future<void> printLog() async {
    while (true) {
      print("运行中...");
      await Future.delayed(Duration(seconds: 5));
    }
  }

  @override
  Widget build(BuildContext context) {
    //  http://124.223.181.243:3000/  http://47.104.103.63/test.html
    // return const Browser(url: 'http://124.223.181.243:3000/login');
    return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: AppBar(
          title: const Text('榴莲助手'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (_) => Scaffold(
                          appBar: AppBar(),
                            body: const WebPage(url: 'http://124.223.181.243:3000/login')
                        )
                    )
                );
              },
              child: const Text(
                '登录',
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        ),
        body: const SafeArea(
          child: WebPage(url: 'http://124.223.181.243:3000/'),
        ));
  }
}
