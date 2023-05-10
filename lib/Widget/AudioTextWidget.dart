/*
 * @Author: error: error: git config user.name & please set dead value or install git && error: git config user.email & please set dead value or install git & please set dead value or install git
 * @Date: 2023-05-10 07:41:33
 * @LastEditors: error: error: git config user.name & please set dead value or install git && error: git config user.email & please set dead value or install git & please set dead value or install git
 * @LastEditTime: 2023-05-10 08:03:19
 * @FilePath: /aidytool/lib/Widget/AudioTextWidget.dart
 * @Description: 这是默认设置,请设置`customMade`, 打开koroFileHeader查看配置 进行设置: https://github.com/OBKoro1/koro1FileHeader/wiki/%E9%85%8D%E7%BD%AE
 */
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import '../HttpService.dart';

// 定义一个AudioTextWidget类，继承自StatefulWidget类
class AudioTextWidget extends StatefulWidget {
  // 定义类的成员变量，包括文本和音频url
  final String text;
  final String audioUrl;

  // 定义类的构造函数，接收文本和音频url参数，并调用父类构造函数
  const AudioTextWidget({Key? key, required this.text, required this.audioUrl})
      : super(key: key);

  // 重写createState方法，返回一个_AudioTextWidgetState状态对象
  @override
  State<AudioTextWidget> createState() => _AudioTextWidgetState();
}

class _AudioTextWidgetState extends State<AudioTextWidget> {
  AudioPlayer audioPlayer = AudioPlayer();
  bool _showText = true;

  // 重写State的初始化方法
  @override
  void initState() {
    // 调用父类的初始化方法
    super.initState();
    // 监听播放器状态改变
    audioPlayer.onPlayerStateChanged.listen((PlayerState playerState) async {
      // 打印当前状态
      debugPrint('playerState: ${playerState}');
      // 如果播放器状态为已完成
      if (playerState == PlayerState.completed) {
        // 更新状态，隐藏文本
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

  // 重写State的didUpdateWidget方法
  @override
  void didUpdateWidget(AudioTextWidget oldWidget) {
    // 调用父类的didUpdateWidget方法
    super.didUpdateWidget(oldWidget);
    // 如果新旧属性值不同且新属性不为空
    if (oldWidget.audioUrl != widget.audioUrl && widget.audioUrl != null) {
      // 执行播放音频文件操作
      debugPrint('执行更新didUpdateWidget：');
      _playAudio(widget.audioUrl);
    }
  }


  // 重写build方法
  @override
  Widget build(BuildContext context) {
    // 返回一个透明度控件
    return Opacity(
      // 控制透明度，如果_showText为true，则完全不透明；否则完全透明
      opacity: _showText ? 1.0 : 0,
      child: Container(
        // 添加内边距
        padding: const EdgeInsets.all(10.0),
        // 添加装饰，设置颜色和边角
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.5),
          borderRadius: BorderRadius.circular(5.0),
        ),
        // 添加文本
        child: Text(
          widget.text,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
          ),
          softWrap: true,
        ),
      ),
    );
  }


  @override
  void dispose() {
    audioPlayer.dispose();
    super.dispose();
  }
}
